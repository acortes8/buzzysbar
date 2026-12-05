module ApplicationHelper
  # Classes for a form field, marked as an error when the attribute has one:
  #   form.text_field :name, class: input_class(person, :name)
  def input_class(record, attribute, *extra)
    [ "input", *extra, { "input-error" => record.errors[attribute].any? } ]
  end

  # A nav link, marked as the current page anywhere in its section of the
  # site. Takes link_to's arguments, with or without a block.
  # A text field that suggests the names in the <datalist> with id list, in a
  # list under the field that works on phones too (autocomplete_controller.js).
  # Render the datalist beside it, as before.
  def autocomplete_field(form, method, list:, **options)
    field = form.text_field(method, list:, autocomplete: "off", **options,
      data: { autocomplete_target: "input", action: "input->autocomplete#open focus->autocomplete#open keydown->autocomplete#keydown blur->autocomplete#close" })
    tag.div(field, class: "relative", data: { controller: "autocomplete" })
  end

  def nav_link_to(*args, current: nil, **options, &block)
    path = block ? args.first : args.second
    current = request.path.start_with?(path) if current.nil?
    link_to(*args, **options, aria: { current: ("page" if current) }, &block)
  end
end
