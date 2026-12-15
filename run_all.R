# Run from the RStudio project root in an isolated environment.
local({
  for (script in sort(list.files("code", pattern = "^[0-9]{2}_.*[.]R$", full.names = TRUE))) {
    message(script)
    source(script, local = TRUE)
  }
})
