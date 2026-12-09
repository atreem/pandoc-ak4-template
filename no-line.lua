-- no-line.lua

function HorizontalRule()
  return {}
end

local function is_empty(elem)
  if #elem.content == 0 then
    return true
  end
  for _, inl in ipairs(elem.content) do
    if inl.t == "Str" then
      if inl.text:find("%S") then
        return false -- есть не-пробельный текст
      end
    elseif inl.t == "Space" or inl.t == "SoftBreak" or inl.t == "LineBreak" then
      -- пусто, игнорируем
    else
      return false -- Math, Emph, Strong, Link, Image и т.д. - это содержимое
    end
  end
  return true
end

function Para(elem)
  if is_empty(elem) then
    return {}
  end
  return elem
end

function Plain(elem)
  if is_empty(elem) then
    return {}
  end
  return elem
end