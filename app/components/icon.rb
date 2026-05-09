# frozen_string_literal: true

class Components::Icon < Components::Base
  PATHS = {
    book: '<path d="M3 4.5A1.5 1.5 0 0 1 4.5 3H13v15.5H4.5a1.5 1.5 0 0 1 0-3H13"/>',
    user_circle: '<circle cx="11" cy="8" r="3"/><path d="M5 17a6 6 0 0 1 12 0"/>',
    star: '<path d="M11 3l2.47 5 5.53.8-4 3.9.94 5.5L11 15.6 6.06 18.2 7 12.7l-4-3.9 5.53-.8z"/>',
    clock: '<circle cx="11" cy="11" r="7"/><path d="M11 7v4l2.5 2"/>',
    document: '<path d="M5 3h7l4 4v12H5z"/><path d="M12 3v4h4"/>',
    archive: '<rect x="3" y="4" width="16" height="3" rx="1"/><path d="M5 7h12v11H5z"/><path d="M9 11h4"/>',
    search: '<circle cx="9.5" cy="9.5" r="5"/><path d="m13.5 13.5 4 4"/>',
    bell: '<path d="M11 3a5 5 0 0 0-5 5v3l-2 3h14l-2-3V8a5 5 0 0 0-5-5z"/><path d="M9.5 17a1.5 1.5 0 0 0 3 0"/>',
    plus: '<path d="M11 5v12M5 11h12"/>',
    chevron_down: '<path d="m6 8 5 5 5-5"/>',
    chevron_right: '<path d="m8 5 6 6-6 6"/>',
    chevron_left: '<path d="m14 5-6 6 6 6"/>',
    rows: '<path d="M3 6h16M3 11h16M3 16h16"/>',
    grid: '<rect x="3" y="3" width="6" height="6" rx="1"/><rect x="13" y="3" width="6" height="6" rx="1"/><rect x="3" y="13" width="6" height="6" rx="1"/><rect x="13" y="13" width="6" height="6" rx="1"/>',
    close: '<path d="m6 6 10 10M16 6 6 16"/>',
    dot: '<circle cx="11" cy="11" r="2.5"/>',
    dots: '<circle cx="6" cy="11" r="1.4"/><circle cx="11" cy="11" r="1.4"/><circle cx="16" cy="11" r="1.4"/>',
    check: '<path d="m4 11 4 4 10-10"/>',
    sliders: '<path d="M5 7h6M16 7h3"/><circle cx="13" cy="7" r="2"/><path d="M3 13h3M11 13h8"/><circle cx="8" cy="13" r="2"/>',
    play: '<path d="M7 5v12l10-6z"/>',
    edit: '<path d="m4 16 9-9 3 3-9 9H4z"/><path d="m11 5 3 3"/>',
    link: '<path d="M9 13a3 3 0 0 0 4 0l3-3a3 3 0 1 0-4-4l-1 1"/><path d="M13 9a3 3 0 0 0-4 0l-3 3a3 3 0 1 0 4 4l1-1"/>',
    history: '<path d="M3 11a8 8 0 1 1 3 6"/><path d="M3 5v6h6"/><path d="M11 7v4l3 2"/>',
    warning: '<path d="m11 3 9 16H2z"/><path d="M11 9v4M11 16v.5"/>',
    desktop: '<rect x="3" y="4" width="16" height="11" rx="1"/><path d="M8 19h6"/>',
    eye: '<path d="M2 11s3-6 9-6 9 6 9 6-3 6-9 6-9-6-9-6z"/><circle cx="11" cy="11" r="2.5"/>',
    refresh: '<path d="M4 11a7 7 0 0 1 12-5l2 2"/><path d="M18 4v4h-4"/><path d="M18 11a7 7 0 0 1-12 5l-2-2"/><path d="M4 18v-4h4"/>',
    lightning: '<path d="m11 3-7 11h6l-1 7 7-11h-6z"/>',
    pin: '<path d="M11 3v6l-3 2 6 6 2-3h6"/>',
    bookmark: '<path d="M5 3h12v15l-6-3-6 3z"/>',
    hash: '<path d="M5 7h14M5 13h14M9 3l-2 14M15 3l-2 14"/>',
    folder: '<path d="M3 5h6l2 2h8v10H3z"/>'
  }.freeze

  def initialize(name, size: 16, stroke: 1.6, klass: nil)
    @name = name.to_sym
    @size = size
    @stroke = stroke
    @klass = klass
  end

  def view_template
    path = PATHS[@name] or raise "Unknown icon: #{@name}"
    raw safe(%(<svg viewBox="0 0 22 22" width="#{@size}" height="#{@size}" fill="none" stroke="currentColor" stroke-width="#{@stroke}" stroke-linecap="round" stroke-linejoin="round" class="#{@klass}" aria-hidden="true">#{path}</svg>))
  end
end
