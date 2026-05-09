require "active_record"

ActiveRecord::Base.transaction do
  ChecklistItem.delete_all
  Run.delete_all
  Star.delete_all
  RecentView.delete_all
  RunbookTag.delete_all
  Runbook.update_all(current_version_id: nil)
  RunbookVersion.delete_all
  Runbook.delete_all
  Tag.delete_all
  User.delete_all
  Team.delete_all
  if ActiveRecord::Base.connection.data_source_exists?("runbook_search")
    ActiveRecord::Base.connection.execute("DELETE FROM runbook_search;")
  end

  teams = {
    platform: Team.create!(name: "Platform team"),
    data: Team.create!(name: "Data infra"),
    payments: Team.create!(name: "Payments"),
    growth: Team.create!(name: "Growth"),
    edge: Team.create!(name: "Edge"),
    ops: Team.create!(name: "Ops")
  }

  users = {
    ar: User.create!(name: "Anggia R.", email: "ar@runbook.local", initials: "AR", team: teams[:platform]),
    mk: User.create!(name: "Mira Kondo", email: "mira@runbook.local", initials: "MK", team: teams[:platform]),
    jl: User.create!(name: "Jules L.", email: "jules@runbook.local", initials: "JL", team: teams[:platform]),
    dt: User.create!(name: "Dani Tomas", email: "dani@runbook.local", initials: "DT", team: teams[:payments]),
    ej: User.create!(name: "Eva Jansson", email: "eva@runbook.local", initials: "EJ", team: teams[:data]),
    rs: User.create!(name: "Rafa Soto", email: "rafa@runbook.local", initials: "RS", team: teams[:data]),
    ts: User.create!(name: "Tomas Singh", email: "tomas@runbook.local", initials: "TS", team: teams[:payments]),
    bv: User.create!(name: "Bea Voss", email: "bea@runbook.local", initials: "BV", team: teams[:payments]),
    pk: User.create!(name: "Priya K.", email: "priya@runbook.local", initials: "PK", team: teams[:edge]),
    mr: User.create!(name: "Mateo R.", email: "mateo@runbook.local", initials: "MR", team: teams[:edge]),
    zk: User.create!(name: "Zara K.", email: "zara@runbook.local", initials: "ZK", team: teams[:ops]),
    ho: User.create!(name: "Hana O.", email: "hana@runbook.local", initials: "HO", team: teams[:platform])
  }

  tag_names = %w[database postgres replication billing stripe redis cache events cdn ops pagerduty auth ingest payments grafana wal monitoring backup queue on-call deploy migrations webhooks performance]
  tags = tag_names.index_with { |name| Tag.create!(name: name) }

  runbooks = [
    {
      slug: "restart-postgres-replica-after-lag-spike",
      title: "Restart Postgres replica after lag spike",
      summary: "Promote the standby, drain the primary, and verify the replication slot before re-attaching reads. Use this when the read-replica lag exceeds 30s for more than two consecutive minutes.",
      severity: :critical, owner: :platform,
      tags: %w[database postgres replication],
      runs_count: 38, starred_count: 12,
      author: :mk, published_at: 2.hours.ago, version_number: 14,
      run_in_progress: true,
      body: <<~MD
        ## Prerequisites
        - You have postgres-admin role on the affected cluster
        - An incident channel is open and the on-call platform engineer is paged
        - Most recent backup completed within the last 6 hours (check backups.last_full_at)
        - [ ] Read traffic has been drained from the affected replica — run drain-replica.sh first

        ## Environment
        - **Cluster:** pg-prod-us-east
        - **Region:** us-east-1 (n.virginia)
        - **Service:** orders, billing, ledger
        - **Access:** teleport · postgres-admin
        - **Window:** Any time, paged with incident

        ## Escalation
        - @platform-oncall — PagerDuty, responds within 5 min
        - DBA · Mira Kondo — Slack DM, within 15 min
        - Director of platform · Hana O. — Phone tree, for sustained Sev1

        ## Procedure

        The procedure runs in three phases. Each phase is idempotent — if you bail out mid-step, you can re-run from the top without breaking state. Watch the replication slot status between phases; if it falls behind by more than 60s, escalate before continuing.

        ### 01. Drain reads from the affected replica
        Move the connection pool away before promoting. The drain script flips the read flag in Consul and waits for in-flight queries to complete. Expect this to take 30–90 seconds depending on the longest-running query.

        ```bash:drain-replica.sh
        $ tsh login --proxy=teleport.internal --auth=okta
        $ tsh ssh ops@bastion-prod
        $ ./scripts/drain-replica.sh \\
            --cluster pg-prod-us-east \\
            --replica replica-02 \\
            --grace 90s
        ```

        ### 02. Promote the standby and re-attach the replication slot
        Once the drain reports zero in-flight queries, promote the warm standby. The promote script wraps pg_ctl promote and updates the Consul service tag so the connection pool finds the new primary on its next refresh.

        ```bash:promote-standby.sh
        $ ./scripts/promote-standby.sh \\
            --cluster pg-prod-us-east \\
            --target standby-01

        # wait for promotion to take effect, then verify
        $ psql -h pg-prod-us-east.write.internal \\
            -c "SELECT pg_is_in_recovery();"
        ```

        ### 03. Verify replication, re-attach reads, and close out
        Watch the lag drop back below 5s before unmuting alerts. Update the incident channel with a one-line summary and link this runbook so the next responder can find it.

        ```sql:check-replication.sql
        SELECT client_addr,
               state,
               sync_state,
               pg_wal_lsn_diff(pg_current_wal_lsn(),
                               replay_lsn) AS lag_bytes
        FROM pg_stat_replication
        ORDER BY lag_bytes DESC;
        ```
      MD
    },
    {
      slug: "rotate-stripe-webhook-signing-key",
      title: "Rotate Stripe webhook signing key",
      summary: "Generate new HMAC, deploy to gateway, drop old key after 24h overlap. Standard quarterly task.",
      severity: :high, owner: :payments,
      tags: %w[billing stripe webhooks],
      runs_count: 12, starred_count: 3,
      author: :ar, published_at: 1.day.ago, version_number: 8,
      body: <<~MD
        ## Prerequisites
        - Access to Stripe dashboard with admin role
        - Production deploy permissions for billing-gateway

        ## Environment
        - **Service:** billing-gateway
        - **Owner:** Payments team

        ## Procedure
        ### 01. Generate new HMAC signing secret in Stripe
        Use the Stripe dashboard, never the CLI for production keys.

        ```bash:rotate-key.sh
        $ stripe webhook_endpoints update we_abc \\
            --rotate-signing-secret
        ```

        ### 02. Deploy the new key to the gateway
        Roll the new secret to billing-gateway with a 24h overlap, then retire the old one.
      MD
    },
    {
      slug: "drain-redis-cluster-for-failover",
      title: "Drain Redis cluster for failover",
      summary: "Promote secondary cluster, redirect connection pool, watch hit-rate. Use during cluster degradation.",
      severity: :critical, owner: :data,
      tags: %w[redis cache replication],
      runs_count: 51, starred_count: 6,
      author: :ej, published_at: 5.hours.ago, version_number: 22,
      body: <<~MD
        ## Prerequisites
        - Redis ops role on the affected cluster

        ## Procedure
        ### 01. Drain the primary cluster
        ```bash:drain-redis.sh
        $ ./scripts/drain-redis.sh --cluster cache-prod
        ```

        ### 02. Watch the hit-rate dashboard
        Hit rate should stay above 92% during the cutover.
      MD
    },
    {
      slug: "backfill-missed-billing-events",
      title: "Backfill missed billing events",
      summary: "Replay queued events from the S3 archive into the events service. Idempotent. Run in low-traffic window.",
      severity: :routine, owner: :payments,
      tags: %w[billing events queue],
      runs_count: 6, starred_count: 1,
      author: :ts, published_at: 1.week.ago, version_number: 3,
      body: <<~MD
        ## Prerequisites
        - S3 read access on `archive-billing-events`
        - Run during 02:00–05:00 UTC

        ## Procedure
        ### 01. Replay archive
        ```bash:replay.sh
        $ ./scripts/replay-events.sh --since 2026-05-01
        ```
      MD
    },
    {
      slug: "purge-cdn-edge-cache-by-tag",
      title: "Purge CDN edge cache by tag",
      summary: "Submit a tag-scoped invalidation via the CDN API, watch the hit-rate dashboard for five minutes.",
      severity: :high, owner: :edge,
      tags: %w[cdn cache],
      runs_count: 19, starred_count: 0,
      author: :pk, published_at: 3.days.ago, version_number: 6,
      body: <<~MD
        ## Procedure
        ### 01. Submit purge
        ```bash:purge.sh
        $ curl -X POST https://api.cdn.local/purge --data 'tag=billing'
        ```
      MD
    },
    {
      slug: "refresh-on-call-rotation-in-pagerduty",
      title: "Refresh on-call rotation in PagerDuty",
      summary: "Sync schedule from BambooHR, validate handoff times, post the update to #oncall in Slack.",
      severity: :routine, owner: :ops,
      tags: %w[ops pagerduty on-call],
      runs_count: 4, starred_count: 2,
      author: :ar, published_at: 1.week.ago, version_number: 2,
      body: <<~MD
        ## Procedure
        ### 01. Sync schedule
        ```bash:sync.sh
        $ ./scripts/sync-pagerduty.sh
        ```
      MD
    },
    {
      slug: "diagnose-postgres-replication-lag-with-grafana",
      title: "Diagnose Postgres replication lag with Grafana",
      summary: "Read-side latency dashboards and the queries to run when replication lag jumps. Pair this with the restart playbook before paging anyone.",
      severity: :high, owner: :data,
      tags: %w[database monitoring grafana postgres],
      runs_count: 12, starred_count: 4,
      author: :ej, published_at: 1.day.ago, version_number: 8,
      body: <<~MD
        ## Investigation
        A sustained postgres lag above 5s on any read replica is the canonical signal that the upstream WAL writer is back-pressured. Open the Grafana dashboard and pull lag_bytes by replica.
      MD
    },
    {
      slug: "force-flush-postgres-write-ahead-log",
      title: "Force-flush Postgres write-ahead log",
      summary: "Last-resort: trigger an out-of-band WAL flush on the primary when replication is severely backed up. Side effects on disk IO; coordinate with on-call before running.",
      severity: :critical, owner: :platform,
      tags: %w[database postgres wal],
      runs_count: 5, starred_count: 1,
      author: :jl, published_at: 4.days.ago, version_number: 3,
      body: <<~MD
        ## When NOT to run
        Do not run this if the lag is recoverable through the standard restart procedure. The flush ties up the primary for several minutes and impacts every dependent service.
      MD
    }
  ]

  runbooks.each do |r|
    runbook = Runbook.create!(
      slug: r[:slug], title: r[:title], summary: r[:summary],
      severity: r[:severity], owner_team: teams[r[:owner]],
      runs_count: r[:runs_count], starred_count: r[:starred_count],
      created_at: r[:published_at] - 1.month, updated_at: r[:published_at]
    )

    r[:tags].each { |t| runbook.tags << tags[t] }

    version = runbook.versions.create!(
      number: r[:version_number], status: :published,
      body_markdown: r[:body],
      title_snapshot: r[:title], summary_snapshot: r[:summary],
      severity_snapshot: Runbook.severities[r[:severity]],
      authored_by: users[r[:author]],
      published_at: r[:published_at],
      created_at: r[:published_at] - 1.day, updated_at: r[:published_at]
    )

    # Seed older versions for the version-menu sidebar (Postgres restart only).
    if runbook.slug == "restart-postgres-replica-after-lag-spike"
      [
        {number: 13, label: "Update escalation contact list", author: :mk, days_ago: 4},
        {number: 12, label: "Drain grace period 60s → 90s", author: :ej, days_ago: 14}
      ].each do |v|
        runbook.versions.create!(
          number: v[:number], status: :published,
          body_markdown: r[:body],
          title_snapshot: r[:title], summary_snapshot: v[:label],
          severity_snapshot: Runbook.severities[r[:severity]],
          authored_by: users[v[:author]],
          published_at: v[:days_ago].days.ago,
          created_at: v[:days_ago].days.ago, updated_at: v[:days_ago].days.ago
        )
      end
    end

    runbook.update!(current_version_id: version.id)

    if r[:run_in_progress]
      run = runbook.runs.create!(
        runbook_version: version, started_by: users[:ar],
        status: :running, started_at: 6.minutes.ago
      )
      [
        {kind: :prereq, status: :complete, title: "Drained reads from replica-02",
         note: "drain-replica.sh exit 0",
         started_at: 7.minutes.ago, completed_at: 6.minutes.ago},
        {kind: :step, status: :in_progress, title: "Promote standby-01 to primary",
         detail: "Run the promote script. Wait for the Consul tag to flip before moving on — the connection pool needs ~10 seconds to find the new primary.",
         started_at: 4.minutes.ago, estimate: "elapsed 03m 18s"},
        {kind: :verify, status: :pending, title: "Verify replication lag < 5s on all replicas",
         detail: "Run the check-replication.sql query against the new primary. Sustained values above 5s mean a replica is unhealthy.",
         estimate: "est. 1 min"},
        {kind: :step, status: :pending, title: "Re-attach reads via Consul service tag",
         detail: "Flip the read flag back to enabled. Connection pool refresh interval is 10s.",
         estimate: "est. 30s"},
        {kind: :postflight, status: :pending, title: "Post incident summary to #ops and unmute alerts",
         detail: "Use the post-incident summary template. Link this runbook and the relevant incident timeline.",
         estimate: "est. 5 min"}
      ].each_with_index do |item, idx|
        run.checklist_items.create!(item.merge(position: idx + 1))
      end
    end

    ActiveRecord::Base.connection.execute(
      ActiveRecord::Base.sanitize_sql_array([
        "INSERT INTO runbook_search (runbook_id, title, summary, body, tags, owner) VALUES (?, ?, ?, ?, ?, ?)",
        runbook.id, runbook.title, runbook.summary, version.body_markdown,
        runbook.tags.pluck(:name).join(" "), teams[r[:owner]].name
      ])
    )
  end

  puts "Seeded #{Runbook.count} runbooks, #{Tag.count} tags, #{User.count} users, #{Run.count} runs."
end
