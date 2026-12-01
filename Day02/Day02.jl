function read_data(path::String)
    return parse.(Int, readlines(path))
end

function part_one(l::Vector{Int})
    res = 0
    @assert(res == 0)
    println("Part One: $res")
end

function part_two(l::Vector{Int})
    res = 0
    @assert(res == 0)
    println("Part Two: $res")
end


data = read_data("./Day02/test.txt")
part_one(data)
part_two(data)
