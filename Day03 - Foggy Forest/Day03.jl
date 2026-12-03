function read_data(path::String)
    lines = readlines(path)
    return [lines[y][x] for y ∈ eachindex(lines), x ∈ eachindex(lines[1])]
end

function part_one(map::Matrix)
    res = 0
    h = last(axes(map, 1))
    w = last(axes(map, 2))
    for p ∈ findall(f -> f == '#', map)
        for hc ∈ findall(f -> f == '#', map[p[1], (p[2]+1):end]) .+ (p[2] - 1)
            Δ = hc - p[2] + 1
            if  p[1] + Δ <= h && 
                p[2] + Δ <= w && 
                map[p[1], p[2] + Δ] == '#' && 
                map[p[1] + Δ, p[2]] == '#' && 
                map[p[1] + Δ, p[2] + Δ] == '#'
                res += 1
            end
        end
    end
    @assert(res == 361)
    println("Part One: $res")
end

function part_two(map::Matrix)
    res = 0
    h = last(axes(map, 1))
    w = last(axes(map, 2))
    for y ∈ range(1, h)
        for x ∈ range(1, w)
            for s ∈ range(1, w - x)
                for Θ ∈ range(1, s)
                    if  x + s <= w && 
                        y + s <= h &&
                        map[y, x + Θ] == '#' &&
                        map[y + Θ, x + s] == '#' &&
                        map[y + s - Θ, x] == '#' &&
                        map[y + s, x + s - Θ] == '#'
                        res += 1
                    end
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