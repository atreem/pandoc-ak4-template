-- no-line.lua
-- Удаляет артефакты форматирования, которые часто генерируют LLM в Markdown:
--   * горизонтальные линии (--- / ***), превращающиеся в hr и дающие пустые страницы в Word;
--   * абзацы, состоящие только из пробелов/переводов строк.
-- Остальной текст не трогает.

function HorizontalRule()
  return {}
end

function Para(elem)
  -- удаляем абзацы без содержимого (пустые)
  if #elem.content == 0 then
    return {}
  end
  -- удаляем абзацы, состоящие только из неразрывных/обычных пробелов
  local text = ""
  for _, inl in ipairs(elem.content) do
    if inl.t == "Str" then
      text = text .. inl.text
    end
  end
  if text:gsub("%s", "") == "" then
    return {}
  end
  return elem
end