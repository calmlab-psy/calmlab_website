local function escape_html(value)
  return value:gsub("&", "&amp;"):gsub('"', "&quot;"):gsub("<", "&lt;"):gsub(">", "&gt;")
end

local function stringify(value)
  if value == nil then
    return nil
  end
  return pandoc.utils.stringify(value)
end

local function button(url, variant, icon, label, attributes)
  return '<a class="download-btn download-btn-' .. variant .. '" href="' ..
    escape_html(url) .. '"' .. attributes .. '><span class="download-btn-icon">' ..
    '<i class="bi bi-' .. icon .. '"></i></span>' ..
    '<span class="download-btn-label">' .. label .. '</span></a>'
end

return {
  ["resource-buttons"] = function(args, kwargs, meta)
    local buttons = {}
    local supplied = {}
    for key, value in pairs(kwargs) do
      supplied[key] = value
    end
    local explicit = supplied.demo ~= nil or supplied.download ~= nil or
      supplied.pdf ~= nil or supplied.data ~= nil or supplied.code ~= nil
    local options = {
      {"demo", "pdf", "play-btn", "Demo", ""},
      {"download", "code", "download", "Download", ""},
      {"pdf", "pdf", "download", "Download PDF", " download"},
      {"data", "data", "database", "Data", ' target="_blank" rel="noopener"'},
      {"code", "code", "code-slash", "Code", ' target="_blank" rel="noopener"'}
    }
    for _, option in ipairs(options) do
      local name = option[1]
      local value
      if explicit then
        value = supplied[name]
      else
        value = meta[name]
      end
      local url = stringify(value)
      if url ~= nil and (explicit or (name ~= "demo" and name ~= "download" and url ~= "")) then
        table.insert(buttons, button(url, option[2], option[3], option[4], option[5]))
      end
    end

    local class = "download-buttons"
    if stringify(supplied.layout) == "compact" then
      class = class .. " download-buttons-compact"
      for index, value in ipairs(buttons) do
        buttons[index] = "<p>" .. value .. "</p>"
      end
    end
    return pandoc.RawBlock("html", '<div class="' .. class .. '">' .. table.concat(buttons) .. '</div>')
  end
}
