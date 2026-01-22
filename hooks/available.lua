-- hooks/available.lua
-- Returns a list of available versions for the tool
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#available-hook

function PLUGIN:Available(ctx)
    local http = require("http")

	local storage_url = "https://storage.eu-north1.nebius.cloud/cli"

    local resp, err = http.get({
        url = storage_url,
    })

    if err ~= nil then
        error("Failed to fetch versions: " .. err)
    end
    if resp.status_code ~= 200 then
        error("Bucket API returned status " .. resp.status_code .. ": " .. resp.body)
    end

    local result = {}
    local versions_seen = {}

    -- Parse S3/cloud storage XML bucket listing using pattern matching
    -- XML structure: <Key>release/VERSION/platform/binary</Key>
    -- Extract all <Key> elements and find version numbers
    for key in resp.body:gmatch("<Key>([^<]+)</Key>") do
        -- Extract version from key path (e.g., "release/v1.0.0/..." -> "v1.0.0")
        local version = key:match("release/([^/]+)")

        if version and not versions_seen[version] then
            versions_seen[version] = true
            table.insert(result, {
                version = version,
                note = nil,
            })
        end
    end

    return result
end
