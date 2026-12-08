-- ~/.config/yazi/init.lua: Lua that yazi runs at start, after its own. `mise run install` links it.
--
-- A click on a file. yazi's own version moves to the file on any click and, on a right-click,
-- also opens it. Here a right-click only moves to the file: tmux.conf then shows the yazi
-- right-click menu, whose items act on that file. A left-click is as before (it moves there).
function Entity:click(event, up)
	if up or event.is_middle then -- a button let go, or the middle button: nothing to do
		return
	end
	ya.emit("reveal", { self._file.url }) -- move to the clicked file (and no opening on a right-click)
end
