return {
  ["page-header"] = function(args, kwargs, meta)
    local title = pandoc.utils.stringify(meta.title)
    local subtitle = args[1]
    local contents = {
      pandoc.Div({pandoc.Para({pandoc.Str(title)})}, pandoc.Attr("", {"header-title"}))
    }
    if subtitle ~= nil and pandoc.utils.stringify(subtitle) ~= "" then
      table.insert(contents, pandoc.Div({pandoc.Para(subtitle)}, pandoc.Attr("", {"header-subtitle"})))
    end
    return pandoc.Div({
      pandoc.Div(contents, pandoc.Attr("", {"header-text"}))
    }, pandoc.Attr("", {"page-header"}))
  end
}
