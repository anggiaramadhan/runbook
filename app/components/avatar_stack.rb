# frozen_string_literal: true

class Components::AvatarStack < Components::Base
  def initialize(users, max: 2, extra: 0, size: 28)
    @users = users.to_a
    @max = max
    @extra = extra
    @size = size
  end

  def view_template
    visible = @users.first(@max)
    overflow = (@users.size - visible.size) + @extra

    div(class: "flex items-center -space-x-1.5") do
      visible.each do |u|
        render Components::Avatar.new(u, size: @size, ring: true)
      end
      if overflow.positive?
        span(
          class: "inline-flex items-center justify-center rounded-full bg-paper-2 text-ink-2 ring-2 ring-paper font-medium tabular-nums",
          style: "width: #{@size}px; height: #{@size}px; font-size: 11px;"
        ) { "+#{overflow}" }
      end
    end
  end
end
