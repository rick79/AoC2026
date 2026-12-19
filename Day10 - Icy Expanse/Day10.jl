using DataStructures

function read_data(path::String)
    return [[lines[y][x] for y ∈ eachindex(lines), x ∈ eachindex(lines[1])] for lines ∈ split.(split(read(path, String), "\n\n", keepempty=false), "\n", keepempty=false)]
end


function bfs(s::CartesianIndex, m::Matrix{Char}, e::Char, obstacles::Vector{Char})
    que = [(s, 0)]
    seen = Vector{CartesianIndex}()
    while !isempty(que)
        (p, i) = popfirst!(que)
        m[p] == e && return i
        for d ∈ [CartesianIndex(-1, 0), CartesianIndex(1, 0), CartesianIndex(0, 1), CartesianIndex(0, -1)]
            np = p + d
            (np ∈ seen || m[np] ∈ obstacles || !checkbounds(Bool, m, np)) && continue
            push!(que, (np, i + 1))
            push!(seen, np)
        end
    end
    return nothing
end


function part_one(maps::Vector{Matrix{Char}})
    res = prod([sum([bfs(robot, m, 'S', ['#']) for robot ∈ findall(f -> f == '@', m)]) for m ∈ maps])
    @assert(res == 45164500992)
    println("Part One: $res")
end


function part_two(maps::Vector{Matrix{Char}})
    res = 1
    for map ∈ maps
        h = Dict{CartesianIndex{2}, Float64}()
        shelters = findall(f -> f == 'S', map)
        for shelter ∈ shelters
            que = PriorityQueue{CartesianIndex{2}, Int}()
            que[shelter] = 0
            h[shelter] = 0
            while !isempty(que)
                (p, l) = popfirst!(que)
                for dir ∈ [CartesianIndex(-1, 0), CartesianIndex(1, 0), CartesianIndex(0, 1), CartesianIndex(0, -1)]
                    np = p + dir
                    (map[np] == '#' || !checkbounds(Bool, map, np)) && continue
                    alt = l + 1
                    d = get(h, np, Inf)
                    (alt < d) && (que[np] = h[np] = alt)
                end
            end
        end

        region = 0
        robots = findall(f -> f == '@', map)
        open = PriorityQueue{Tuple{Vector{CartesianIndex{2}}, Int}, Int}()
        open[(robots, 0)] = maximum([h[robot] for robot ∈ robots])
        closed = Set{Vector{CartesianIndex}}()
        while !isempty(open)
            ((robots, g), _) = popfirst!(open)
            all(map[r] == 'S' for r ∈ robots) && (region = g; break)
            push!(closed, robots)
            for d ∈ [CartesianIndex(-1, 0), CartesianIndex(1, 0), CartesianIndex(0, 1), CartesianIndex(0, -1)]
                nrobots = copy(robots)
                w = 0
                for i ∈ eachindex(robots)
                    np = robots[i] + d
                    map[np] == '#' && (w += 1; continue)
                    nrobots[i] = np
                end
                (nrobots ∈ closed || w == length(robots)) && continue
                open[(nrobots, g + 1)] = g + maximum([h[nrobot] for nrobot ∈ nrobots])
            end
        end
        res *= region
    end
    
    @assert(res == 946033200)
    println("Part Two: $res")
end


data = read_data("./Day10 - Icy Expanse/data.txt")

part_one(data)
part_two(data)

