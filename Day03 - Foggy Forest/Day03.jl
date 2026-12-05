function read_data(path::String)
    lines = readlines(path)
    return [lines[y][x] for y ∈ eachindex(lines), x ∈ eachindex(lines[1])]
end

function part_one(map::Matrix)
    res = 0
    for o ∈ findall(f -> f == '#', map)
        for c ∈ findall(f -> f == '#', map[o[1], (o[2]+1):end]) .+ (o[2] - 1)
            d = c - o[2] + 1
            if  checkbounds(Bool, map, o[1] + d, o[2] + d) && 
                checkbounds(Bool, map, o[1] + d, o[2]) &&
                map[o[1] + d, o[2]] == '#' && 
                map[o[1] + d, o[2] + d] == '#'
                res += 1
            end
        end
    end
    @assert(res == 361)
    println("Part One: $res")
end

function part_two(map::Matrix)
    res = 0
    for o ∈ findall(f -> f == '#', map)
        for c ∈ findall(f -> f == '#', map[o[1]:end, (o[2]+1):end]) .+ (o - CartesianIndex(1, 0))
            if o != c
                d = abs(c[1] - o[1]) + abs(c[2] - o[2])
                Θ = c[1] - o[1]
                if  checkbounds(Bool, map, o[1] + d - Θ , o[2] - Θ) && 
                    checkbounds(Bool, map, o[1] + d, o[2] + d - 2 * Θ) && 
                    map[o[1] + d - Θ, o[2] - Θ] == '#' &&
                    map[o[1] + d, o[2] + d - 2 * Θ] == '#'
                    res += 1
                end
            end
        end
    end
    @assert(res == 1880)
    println("Part Two: $res")
end

data = read_data("./Day03 - Foggy Forest/data.txt")
part_one(data)
part_two(data)