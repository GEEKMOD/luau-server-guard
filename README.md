# luau-server-guard

Lightweight, zero-dependency RemoteEvent rate-limiter and strict payload schema validator for Roblox Luau server-authoritative architectures.

## Features
- **Per-Player Rate Limiting:** Prevents RemoteEvent flooding with configurable cooldowns and automatic player cleanup.
- **Strict Payload Validation:** Rejects mismatched types, `NaN`/`Inf` numeric exploits, out-of-range numbers, and oversized strings before game logic runs.

## Quick Example

    local ServerGuard = require(script.ServerGuard)
    local guard = ServerGuard.new(0.15)

    local PurchaseSchema = {
        itemId = { expectedType = "string", maxLength = 32 },
        quantity = { expectedType = "number", min = 1, max = 99 },
    }

    RemoteEvent.OnServerEvent:Connect(function(player, payload)
        if not guard:CheckRateLimit(player) then return end
        local ok, err = ServerGuard.ValidatePayload(payload, PurchaseSchema)
        if not ok then
            warn("Blocked invalid payload from " .. player.Name .. ": " .. tostring(err))
            return
        end
        -- Safe to process
    end)