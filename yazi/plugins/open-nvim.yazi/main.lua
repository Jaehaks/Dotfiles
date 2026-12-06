--- @since 26.9.1

local function info(content)
	return ya.notify {
		title = "Nvim",
		content = content,
		timeout = 2,
		level = 'error',
	}
end

local hovered_url = ya.sync(function()
	local h = cx.active.current.hovered -- nil when the directory is empty
	return h and tostring(h.url)
end)

return {
	entry = function()
		local path = hovered_url()
		if not path then
			info('Nvim Error : There is no hovered file')
			return
		end

		local _permit = ui.hide()
		-- use INHERIT as stdin/stdout/stderr for interactive app like nvim
		local status, err = Command("nvim")
						 	:arg(path)
							:stdin(Command.INHERIT)
							:stdout(Command.INHERIT)
							:stderr(Command.INHERIT)
							:status()
		_permit:drop() -- restore yazi before showing error
		if not status then
			return info("Nvim Error : Failed to run nvim (code : " .. tostring(err) .. ")")
		end
	end,
}
