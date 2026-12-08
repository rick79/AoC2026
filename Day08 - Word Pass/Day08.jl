function read_data(path)
    lines = readlines(path)
    seed = string(split(lines[1], ' ')[end])
    s = parse(Int, split(lines[2], ' ')[end])
    l = parse(Int, split(lines[3], ' ')[end])
    return (seed, s, l)
end

function part_one(seed::String, s::Int, l::Int)
    pass = seed
    m = s + l
    n = 1
    while length(pass) <= m
        pass = string(pass, reverse(pass[n:(n + (n-1))]))
        n += 1
    end
    res = pass[s:(s + l - 1)]
    @assert(res == "fhpqmsdhpqnfqmfh")
    println("Part One: $res")
end

function tn(n::Int)
    return (n * (n + 1)) ÷ 2
end

function findn(i::Int, o::Int)
    n = 1
    m = 0
    while m < i
        m = tn(n) + o
        n += 1
    end
    return n - 1
end

function part_two(seed::String, s::Int, l::Int)
    sl = length(seed)
    function inner(i::Int)
        (i <= sl) && return seed[i]
        n = findn(i, sl)
        return inner(n + (tn(n) + sl) - i)
    end
    res = ""
    for i ∈ s:(s + l - 1)
        res *= inner(i)
    end
    @assert(res == "mqnfsdqpqnfsdhpm")
    println("Part Two: $res")
end

(seed,s, l) = read_data("./Day08 - Word Pass/data.txt")
part_one(seed, s, l)
part_two(seed, s + 100000000000000, l)
