function compute.auxiliary.newEmptyThread(id, sz)
    return {
        id = id,
        cr = nil,
        finalFn = nil,
        size = sz or 1000,
        build = function() end,
    }
end
