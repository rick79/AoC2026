function read_data(path::String, order::String)
    m = Dict([c => i for (i, c) ∈ enumerate(order)])
    o = [m[c] for c ∈ order]
    l = length(o)
    return ([(Δ = o[x] - o[y]) > 0 ? Δ : l + Δ for y ∈ eachindex(o), x ∈ eachindex(o)], [m[c] for c ∈ readline(path)], l)
end

function part_one(dist::Matrix{Int}, program::Vector{Int}, s::Int)
    res = dist[s, program[1]] + sum([dist[program[i], program[i+1]] for i ∈ range(1, length(program)-1)])
    @assert(res == 3716)
    println("Part One: $res")
end

function part_two(dist::Matrix{Int}, program::Vector{Int}, l::Int)
    res = 0
    p = c = 1
    m = maximum(dist)
    for _ ∈ 1:l
        if c ∈ program
            res += m * (count(f -> f == c, program) - 1) + dist[p, c]
            p = c
        end
        ((c -= 1) <= 0) && (c = l)
    end
    @assert(res == 6217)
    println("Part Two: $res")
end

(dist, program, l) = read_data("./Day02 - Fulminating Farmland/data.txt", "roygbv")
part_one(dist, program, 1)
part_two(dist, program, l)
