function read_data(path::String)
    d = Dict{Int, Int}()
    for id ∈ parse.(Int, readlines(path))
        d[id] = get(d, id, 0) + 1
    end
    return sort([(k, v) for (k, v) ∈ d], by = x -> x[2])
end

function part_one(list::Vector{Tuple{Int, Int}})
    res = prod([i for (i, v) ∈ list[end-2:end]])
    @assert(res == 65837772)
    println("Part One: $res")
end

function part_two(list::Vector{Tuple{Int, Int}})
    res = prod([i for (i, v) ∈ list[1:3]])
    @assert(res == 49776384)
    println("Part Two: $res")
end

data = read_data("./Day01 - Dusty Shed/data.txt") #144.167 μs (4080 allocations: 329.89 KiB)
part_one(data)
part_two(data)
