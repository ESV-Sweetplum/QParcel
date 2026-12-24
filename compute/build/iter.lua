function compute.iter(id, arr, sz)
    local thread = compute.auxiliary.newEmptyThread(id, sz)

    thread.forEach = function(f)
        local newThr = thread
        local fn = function()
            local ct = #arr
            for idx, v in ipairs(arr) do
                f(v)
                if idx % thread.size == 0 then coroutine.yield('', idx / ct) end
            end
        end
        newThr.onFinalize = function(g)
            newThr.finalFn = g
            return newThr
        end

        newThr.cr = coroutine.create(fn)
        newThr.build = function() compute.auxiliary.insertToQueue(thread) end

        return newThr
    end

    thread.filter = function(f)
        local tinsert = table.insert
        local newThr = thread
        local fn = function()
            local ct = #arr
            local out = {}
            for idx, v in pairs(arr) do
                if f(v) then tinsert(out, v) end
                if idx % thread.size == 0 then coroutine.yield('', idx / ct) end
            end

            return out
        end
        newThr.onFinalize = function(g)
            newThr.finalFn = g
            return newThr
        end

        newThr.cr = coroutine.create(fn)
        newThr.build = function() compute.auxiliary.insertToQueue(thread) end

        return newThr
    end

    thread.reduce = function(f, init)
        local newThr = thread
        newThr.onFinalize = function(g)
            newThr.finalFn = g

            return newThr
        end
        local fn = function()
            local ct = #arr
            local r = init
            for idx, v in ipairs(arr) do
                r = f(r, v, idx)
                if idx % thread.size == 0 then coroutine.yield('', idx / ct) end
            end

            return r
        end

        newThr.cr = coroutine.create(fn)
        newThr.build = function() compute.auxiliary.insertToQueue(thread) end

        return newThr
    end

    return thread
end

function compute.iter2(id, arr, sz)
    local thread = compute.auxiliary.newEmptyThread(id, sz)

    thread.reduce = function(f, init)
        local newThr = thread
        newThr.onFinalize = function(g)
            newThr.finalFn = g

            return newThr
        end
        local fn = function()
            local ct = #arr
            local r = init
            local prev = arr[1]
            for i = 2, ct do
                local this = arr[i]
                r = f(r, this, prev, i)
                if i % thread.size == 0 then coroutine.yield('', i / ct) end
                prev = this
            end

            return r
        end

        newThr.cr = coroutine.create(fn)
        newThr.build = function() compute.auxiliary.insertToQueue(thread) end

        return newThr
    end

    return thread
end

function compute.loop(id, n, sz)
    local thread = compute.auxiliary.newEmptyThread(id, sz)

    thread.forEach = function(f)
        local newThr = thread
        local fn = function()
            for i = 1, n do
                f(i)
                if i % thread.size == 0 then coroutine.yield('', i / n) end
            end
        end
        newThr.onFinalize = function(g)
            newThr.finalFn = g
            return newThr
        end

        newThr.cr = coroutine.create(fn)
        newThr.build = function() compute.auxiliary.insertToQueue(thread) end

        return newThr
    end

    thread.reduce = function(f, init)
        local newThr = thread
        newThr.onFinalize = function(g)
            newThr.finalFn = g

            return newThr
        end
        local fn = function()
            local r = init
            for i = 1, n do
                r = f(r, i)
                if i % thread.size == 0 then coroutine.yield('', i / n) end
            end

            return r
        end

        newThr.cr = coroutine.create(fn)
        newThr.build = function() compute.auxiliary.insertToQueue(thread) end

        return newThr
    end

    return thread
end
