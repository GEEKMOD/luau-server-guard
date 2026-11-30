--!strict
-- ServerGuard: Lightweight RemoteEvent payload & rate-limit validator for Roblox Luau

local ServerGuard = {}
ServerGuard.__index = ServerGuard

export type SchemaRule = {
    expectedType: string,
    optional: boolean?,
    min: number?,
    max: number?,
    maxLength: number?,
}

export type ServerGuard = typeof(setmetatable({} :: {
    _cooldown: number,
    _lastCalls: { [number]: number },
}, ServerGuard))

function ServerGuard.new(cooldownSeconds: number?): ServerGuard
    return setmetatable({
        _cooldown = cooldownSeconds or 0.1,
        _lastCalls = {} :: { [number]: number },
    }, ServerGuard)
end

function ServerGuard:CheckRateLimit(player: Player): boolean
    if typeof(player) ~= "Instance" or not player:IsA("Player") then
        return false
    end

    local now = os.clock()
    local last = self._lastCalls[player.UserId]
    if last and (now - last) < self._cooldown then
        return false
    end

    self._lastCalls[player.UserId] = now
    return true
end

function ServerGuard.ValidatePayload(payload: any, schema: { [string]: SchemaRule }): (boolean, string?)
    if typeof(payload) ~= "table" then
        return false, "Payload must be a table"
    end

    for key, rule in pairs(schema) do
        local val = payload[key]

        if val == nil and rule.optional then
            continue
        end

        if typeof(val) ~= rule.expectedType then
            return false, `Invalid type for '{key}': expected {rule.expectedType}, got {typeof(val)}`
        end

        if rule.expectedType == "number" then
            if val ~= val or val == math.huge or val == -math.huge then
                return false, `NaN or Inf rejected for '{key}'`
            end
            if rule.min and val < rule.min then
                return false, `Value for '{key}' below minimum ({rule.min})`
            end
            if rule.max and val > rule.max then
                return false, `Value for '{key}' exceeds maximum ({rule.max})`
            end
        elseif rule.expectedType == "string" and rule.maxLength and #val > rule.maxLength then
            return false, `String '{key}' exceeds max length ({rule.maxLength})`
        end
    end

    return true, nil
end

function ServerGuard:CleanupPlayer(player: Player)
    if typeof(player) == "Instance" and player:IsA("Player") then
        self._lastCalls[player.UserId] = nil
    end
end

return ServerGuard