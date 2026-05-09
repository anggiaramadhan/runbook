# frozen_string_literal: true

class Components::Avatar < Components::Base
  COLORS = %w[
    #6F8AA1 #B26B66 #6F8B6E #A98C5C #7A6FA1 #8C7252 #5C7A8B #B07A4F
    #708F5C #8B5C7A #5C8B83 #A88E70 #6F5C8B #5C8B5C #8B5C5C
  ].freeze

  def initialize(user, size: 28, ring: false)
    @user = user
    @size = size
    @ring = ring
  end

  def view_template
    return unless @user

    initials = (@user.respond_to?(:initials) ? @user.initials : @user.to_s).to_s.upcase[0, 2]
    bg = COLORS[(@user.respond_to?(:id) ? @user.id : initials.sum) % COLORS.size]
    box = @size
    font = (box * 0.42).round
    classes = "inline-flex items-center justify-center rounded-full font-mono font-semibold text-[#FBF8EF] select-none"
    classes += " ring-2 ring-paper" if @ring

    span(
      class: classes,
      style: "width: #{box}px; height: #{box}px; font-size: #{font}px; background: #{bg};"
    ) { initials }
  end
end
