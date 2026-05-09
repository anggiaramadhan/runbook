module Runbooks
  class IndexFilter
    Chip = Data.define(:prefix, :label, :remove_params)

    SORTS = {
      "recent" => {scope: :recently_updated, label: "Recently updated"},
      "alpha" => {scope: :alphabetical, label: "A→Z"},
      "runs" => {scope: :most_run, label: "Most run"},
      "starred" => {scope: :starred_first, label: "Most starred"}
    }.freeze

    SEVERITY_LABELS = {1 => "Critical", 2 => "High", 3 => "Routine"}.freeze

    def initialize(params)
      @params = params
    end

    def scope
      base = Runbook
        .includes(:tags, {owner_team: :users}, {current_version: :authored_by})
        .with_severity(severity)
        .with_tag(tag&.id)
        .owned_by(team&.id)

      base.public_send(SORTS[sort_key][:scope])
    end

    def sort_key
      key = @params[:sort].presence
      SORTS.key?(key) ? key : "recent"
    end

    def sort_label
      SORTS[sort_key][:label]
    end

    def view_mode
      (@params[:view] == "grid") ? :grid : :rows
    end

    def severity
      return nil if @params[:severity].blank?
      @params[:severity].to_i
    end

    def tag
      @tag ||= Tag.find_by(slug: @params[:tag]) if @params[:tag].present?
    end

    def team
      @team ||= Team.find_by(slug: @params[:owner]) if @params[:owner].present?
    end

    def applied_chips
      chips = []
      if (sev = severity)
        chips << Chip.new(prefix: "severity", label: SEVERITY_LABELS[sev], remove_params: params_without(:severity))
      end
      if tag
        chips << Chip.new(prefix: "tag", label: tag.name, remove_params: params_without(:tag))
      end
      if team
        chips << Chip.new(prefix: "owner", label: team.name, remove_params: params_without(:owner))
      end
      chips
    end

    def any_filter? = applied_chips.any?

    def clear_params
      params_without(:severity, :tag, :owner)
    end

    private

    def params_without(*keys)
      base_params.except(*keys.map(&:to_s)).merge(only_path: true)
    end

    def base_params
      @base_params ||= @params.respond_to?(:to_unsafe_h) ? @params.to_unsafe_h : @params.to_h
    end
  end
end
