-- Functions that third-party addons we ship call but the 3.3.5 client lacks.
-- RegisterAddonMessagePrefix arrived in 4.1; on 3.3.5 every addon message prefix already works without it, so a stub
-- that reports success keeps addons such as ActionBarSaver from raising an error at login.
if not RegisterAddonMessagePrefix then
    RegisterAddonMessagePrefix = function()
        return true
    end
end
