function read_data(path::String)
    lines = readlines(path)
    G = Dict{Int, Set{Int}}()
    for line ∈ lines
        nodes = parse.(Int, string.(split(line, ['-', ','])))
        for n ∈ nodes[2:end]
            s1 = get(G, n, Set{Int}())
            s2 = get(G, nodes[1], Set{Int}())
            push!(s1, nodes[1])
            push!(s2, n)
            G[n] = s1
            G[nodes[1]] = s2
        end
    end
    return G
end

function floyd_warshall(G::Dict{Int, Set{Int}})
    m = maximum(keys(G))
    dist = fill(Inf, m, m)
    for v ∈ keys(G)
        for u ∈ G[v]
            dist[v, u] = 1
            dist[u, v] = 1
        end
    end
    for v ∈ keys(G)
        dist[v, v] = 0
    end
    for k ∈ 1:m
        for i ∈ 1:m
            for j ∈ 1:m
                if dist[i,j] > dist[i,k] + dist[k,j]
                    dist[i,j] = dist[i,k] + dist[k,j]
                end
            end
        end
    end
    return dist
end

function rangesearch(y::Int, x::Int, r::Int)
    res = Set{Tuple{Int, Int}}()
    seen = Set{Tuple{Int, Int}}()
    q = [(y, x)]
    while !isempty(q)
        (y2, x2) = popfirst!(q)
        ((y2, x2) ∈ seen) && continue
        (y2 < 0 || x2 < 0) && continue
        push!(seen, (y2, x2))
        d = abs(y2 - y) + abs(x2 - x)
        if d == r
            push!(res, (y2, x2))
        elseif d > r
            continue
        end
        push!(q, (y2, x2 + 1))
        push!(q, (y2, x2 - 1))
        push!(q, (y2 + 1, x2))
        push!(q, (y2 - 1, x2))
    end
    return res
end

function part_one(dist::Matrix{Float64}, V::Vector{Int})
    (_, res) = findmin([maximum([i for i ∈ dist[v, :] if i < Inf]) for v ∈ V])
    @assert(res == 1330)
    println("Part One: $res")
end

function part_two(G::Dict{Int, Set{Int}}, dist::Matrix{Float64}, coords::Vector{Tuple{Int, Int, Int}}, id::Int)
    res = (0, 0)

    U = Set(map(f -> (id, f[1], f[2]), collect(rangesearch(first(coords)[2], first(coords)[3], floor(Int, dist[first(coords)[1], id])))))
    for (i, y, x) ∈ coords[2:end]
        U = intersect(U, Set(map(f -> (id, f[1], f[2]), collect(rangesearch(y, x, floor(Int, dist[i, id]))))))
    end
    
    corners = findall(f -> length(G[f]) == 2, sort(collect(keys(G))))
    C = Vector{Set{Tuple{Int, Int, Int}}}()
    for corner ∈ corners
        Ct = Set(map(f -> (corner, f[1], f[2]), collect(rangesearch(first(coords)[2], first(coords)[3], floor(Int, dist[first(coords)[1], corner])))))
        for (i, y, x) ∈ coords[2:end]
            Ct = intersect(Ct, Set(map(f -> (corner, f[1], f[2]), collect(rangesearch(y, x, floor(Int, dist[corner, i]))))))
        end
        push!(C, Ct)
    end

    for (i1, y1, x1) ∈ U
        r = 0
        for corners ∈ C
            rt = 0
            for (i2, y2, x2) ∈ corners
                (abs(y2 - y1) + abs(x2 - x1) == floor(Int, dist[i1, i2])) && (rt += 1)
            end
            (rt > 0) && (r += 1)            
        end
        (r == 4) && (res = (y1, x1))
    end
    @assert(res == (35,54))
    println("Part Two: $(res[1]),$(res[2])")
end

G = read_data("./Day06 - Obscured Airfield/data.txt")
dist = floyd_warshall(G)
part_one(dist, sort(collect(keys(G))))
part_two(G, dist, [(1, 47, 30), (2, 29, 59), (3, 56, 35)], 2026)
