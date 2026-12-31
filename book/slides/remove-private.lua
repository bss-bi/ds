-- Remove instructor content after knitr has evaluated its R chunks.
function Div(div)
  if div.classes:includes("private") then
    return {}
  end
end
