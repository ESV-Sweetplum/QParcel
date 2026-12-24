---Returns a number that is `(t * 100)%` of the way from travelling between `a` and `b`.
---@generic T: number | integer | Vector2 | Vector3 | Vector4
---@param a T
---@param b T
---@param t T | number
---@return T
function math.lerp(a, b, t) return a + (b - a) * t end

---On a number line, returns the percentage of which `x` is, progressing from `a` to `b`.
---@generic T: number | integer | Vector2 | Vector3 | Vector4
---@param a T
---@param b T
---@param x T
---@return T
function math.inverseLerp(a, b, x) return (x - a) / (b - a) end

math.iLerp = math.inverseLerp
