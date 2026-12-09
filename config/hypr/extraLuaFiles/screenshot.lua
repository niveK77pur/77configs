local submap_name = "screenshot"

local nsc = "@noctalia@ msg %s --no-save-to-file --copy-to-clipboard --freeze-screen %s"
local nsc_pipe = "--pipe-to-command --pipe-command '%s'"

hl.bind("@mainMod@ + X", hl.dsp.submap(submap_name))

hl.define_submap(submap_name, "reset", function()
	hl.bind("@mainMod@ + S", hl.dsp.exec_cmd(nsc:format("screenshot-region", "--no-annotate")))
	hl.bind("@mainMod@ + E", hl.dsp.exec_cmd(nsc:format("screenshot-region", "--annotate")))

	hl.bind("@mainMod@ + W", hl.dsp.exec_cmd(nsc:format("screenshot-window", "--no-annotate")))
	hl.bind("@mainMod@ + SHIFT + W", hl.dsp.exec_cmd(nsc:format("screenshot-window", "--annotate")))

	hl.bind("@mainMod@ + F", hl.dsp.exec_cmd(nsc:format("screenshot-fullscreen", "--no-annotate")))
	hl.bind("@mainMod@ + SHIFT + F", hl.dsp.exec_cmd(nsc:format("screenshot-fullscreen", "--annotate")))

	hl.bind(
		"@mainMod@ + R",
		hl.dsp.exec_cmd(nsc:format("screenshot-region", nsc_pipe:format("@magick@ - -resize 400x - | wl-copy")))
	)

	hl.bind("@mainMod@ + T", hl.dsp.exec_cmd("@hyprshot-tesseract@"))
end)
