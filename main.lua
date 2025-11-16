local mp = require "mp";

function splitText(text, delim)
    local ret = {}
    for token in string.gmatch(text, delim) do
        ret[#ret + 1] = token;
    end

    return ret;
end

function printTable(input)
    if (type(input) ~= 'table') then return tostring(input) end

    local out = {}

    for k, v in pairs(input) do
        out[#out + 1] = table.concat {
            k,
            ':',
            printTable(v),
        }
    end

    return '{' .. table.concat(out, ', ') .. '}'
end

function logprop(...)
    local props = { ... }

    print("")

    for _, v in ipairs(props) do
        local tokens = splitText(v, "[^:]+");

        if (#tokens == 1 or tokens[1] ~= 'nat') then
            local prop = mp.get_property(v);

            if (prop == nil) then prop = '<NIL>' end;

            print(tokens[#tokens] .. " = " .. prop);
            goto continue
        end

        local prop = mp.get_property_native(tokens[2]);

        if (prop == nil) then
            print(tokens[2] .. ' = <NIL>');
            goto continue;
        end

        if (type(prop) == "string") then
            print(tokens[2] .. ' = "' .. prop .. '"')
            goto continue;
        end

        if (type(prop) ~= "table") then
            print(tokens[2] .. ' = ' .. prop);
            goto continue;
        end

        local rows = 0;
        for _, _ in pairs(prop) do
            rows = rows + 1
        end

        print(table.concat {
            tokens[2],
            " = ",
            tostring(prop),
            " -> logging rows (#rows = ", rows, ')' })
        for k, v in pairs(prop) do
            print(tokens[2] .. '[' .. tostring(k) .. '] = ' .. printTable(v));
        end

        ::continue::
    end
end

mp.add_key_binding("", "logprop", logprop)
