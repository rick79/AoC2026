function read_data(path::String)
    raw = split(read(path, String), "\n\n", keepempty = false)
    data = Dict{Char, Tuple{Matrix{Char}, Matrix{Char}}}()
    for i ∈ range(1, length(raw), step = 3)
        id = raw[i][end-2:end-2][1]
        m = split(raw[i + 1])
        r = split(raw[i + 2])
        M = [m[y][x] for y ∈ eachindex(m), x ∈ eachindex(m[1])]
        R = [r[y][x] for y ∈ eachindex(r), x ∈ eachindex(r[1])]
        data[id] = (M, R)
    end
    return data
end


function prioritypop!(q::Vector{Tuple{Int, Int, Int, Int}})
    i = argmin(last.(q))
    r = q[i]
    deleteat!(q, i)
    return r
end


function floyd_warshall(m::Matrix{Char})
    h = last(axes(m, 1))
    w = last(axes(m, 2))
    l = h * w
    dist = fill(Inf, l, l)
    for y1 ∈ 1:h, x1 ∈ 1:w
        m[y1, x1] == '#' && continue
        v = LinearIndices(m)[y1, x1]
        for (Δy, Δx) ∈ [(-1, 0), (0, 1), (1, 0), (0, -1)]
            y2 = y1 + Δy
            x2 = x1 + Δx
            (!checkbounds(Bool, m, y2, x2) || m[y2, x2] == '#') && continue
            u = LinearIndices(m)[y2, x2]
            dist[v, u] = dist[u, v] = 1
            v == u && (dist[v, v] = 0)
        end
    end
    for k ∈ 1:l, i ∈ 1:l, j ∈ 1:l
        (dist[i,j] > dist[i,k] + dist[k,j]) && (dist[i,j] = dist[i,k] + dist[k,j])
    end
    return dist
end


function part_one(G::Dict{Char, Tuple{Matrix{Char}, Matrix{Char}}})
    s = last(axes(G['T'][1], 1))
    h = s ÷ 2 + 1
    positions = [(1, h), (h, s), (s, h), (h, 1)]
    directions = Dict([1 => (-1, 0), 2 => (0, 1), 3 => (1, 0), 4 => (0, -1)])
    mundane = Dict{Char, Dict{Int, Dict{Int, Float64}}}()
    for (id, (_, M)) ∈ G
        dist =  Dict{Int, Dict{Int, Float64}}()
        d = floyd_warshall(M)
        for i ∈ 1:3, ii ∈ (i+1):4
            i == ii && continue
            v = LinearIndices(M)[positions[i][1], positions[i][2]]
            u = LinearIndices(M)[positions[ii][1], positions[ii][2]]
            dist[i] = get(dist, i, Dict{Int, Float64}())
            dist[ii] = get(dist, ii, Dict{Int, Float64}())
            dist[i][ii] = dist[ii][i] = d[v, u]
        end
        mundane[id] = dist
    end
    
    cache = Dict{Tuple{Char, Int, Int}, Dict{Int, Dict{Int, Float64}}}()
    function inner(id::Char, r::Int, f::Int)
        r == 0 && return mundane[id]
        haskey(cache, (id, r, f)) && return cache[(id, r, f)]
        start = (positions[f][1], positions[f][2], f, 0)
        q = [start]
        dist = Dict{Int, Dict{Int, Float64}}()
        seen = Set{Tuple{Int, Int, Int}}()
        while !isempty(q)
            (y, x, d1, l) = prioritypop!(q)
            (y, x, d1) ∈ seen && continue
            push!(seen, (y, x, d1))
            cd = inner(G[id][1][y, x], r - 1, d1)
            d2 = findfirst(f -> f == (y, x), positions)
            if !isnothing(d2) && haskey(cd, d1) && haskey(cd[d1], d2)
                nl = l + cd[d1][d2]
                dist[f] = get(dist, f, Dict{Int, Float64}())
                dist[d2] = get(dist, d2, Dict{Int, Float64}())
                (nl < get(dist[f], d2, Inf)) && (dist[f][d2] = dist[d2][f] = nl)
            end
            for (d3, (Δy, Δx)) ∈ directions
                ny = y + Δy
                nx = x + Δx
                nd = ((d3 + 1) % 4) + 1
                (d1 == d3 || (ny, nx, nd) ∈ seen || !checkbounds(Bool, G[id][2], ny, nx) || !(haskey(cd, d3) && haskey(cd[d1], d3)) || isinf(cd[d1][d3])) && continue
                push!(q, (ny, nx, nd, l + cd[d1][d3] + 1))
            end
        end
        cache[(id, r, f)] = dist
        return dist
    end

    t = inner('T', 9, 4)
    res = Int(t[4][2])
    @assert(res == 969026638395306)
    println("Part One: $res")
end


data = read_data("./Day12 - Unfathomable Workshop/data.txt")
part_one(data)