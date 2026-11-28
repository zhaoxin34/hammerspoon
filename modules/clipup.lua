--------------------------------------------------------
-- 上传剪贴板图片到 rustfs，并把返回的 URL 写回剪贴板
--------------------------------------------------------

local log = hs.logger.new("clipup", "info")

local obj = {}

-- 脚本放在 ~/.config/bin 下（git 跟踪），用 HOME 拼绝对路径，避免依赖 GUI 进程的 PATH
local function scriptPath()
    return os.getenv("HOME") .. "/.config/bin/clipup"
end

local function trim(s)
    return (s or ""):gsub("%s+$", "")
end

--- 执行 clipup：成功后把 URL 复制到剪贴板并提示，失败时提示错误
function obj.run()
    local path = scriptPath()
    if hs.fs.attributes(path) == nil then
        hs.alert.show("clipup: 找不到 " .. path)
        return
    end

    hs.task.new(path, function(exitCode, stdOut, stdErr)
        stdOut = trim(stdOut)
        stdErr = trim(stdErr)
        log.i(string.format("clipup exit=%s out=%q err=%q", tostring(exitCode), stdOut, stdErr))

        local url = stdOut:match("^%s*(%S+)")
        if exitCode == 0 and url then
            hs.pasteboard.setContents(url)
            -- 剪贴板可能被别的工具（如截图类 app）改写，所以 URL 同时用 alert 显示一份
            hs.alert.show("clipup: " .. url)
        else
            local msg = (stdErr ~= "" and stdErr) or stdOut
            hs.alert.show("clipup 失败: " .. msg)
        end
    end):start()
end

return obj
