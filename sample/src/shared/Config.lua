-- Coin Collector (the harness sample game) -- shared tuning constants.
-- Original code, written for the playtest-harness package as the
-- minimal worked example: one collect pad, one upgrade pad, one
-- remote, one passive-income tick. Nothing here is from any shipped
-- game.
return {
	COIN_VALUE = 5,    -- coins granted per collect
	UPGRADE_COST = 20, -- coins charged per upgrade
	PING_TIP = 1,      -- coins granted per Ping remote
	-- passive income: profile.upgrades coins per 1s tick
}
