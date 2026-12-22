function read_data(path::String)
    lines = readlines(path)
    return [lines[y][x] for y ∈ eachindex(lines), x ∈ eachindex(lines[1])]
end


@inline function getpos(p::CartesianIndex, m::Matrix{Char}, d::Char = '#') checkbounds(Bool, m, p) && return m[p]; return d end
@inline function dof(p::CartesianIndex, m::Matrix{Char}) return sum([getpos(p + Δ, m) == '.' for Δ ∈ [CartesianIndex(-1, 0), CartesianIndex(1, 0), CartesianIndex(0, - 1), CartesianIndex(0, 1)]]) end
@inline function above(p::CartesianIndex) return p + CartesianIndex(-1, 0) end
@inline function below(p::CartesianIndex) return p + CartesianIndex(1, 0) end
@inline function left(p::CartesianIndex) return p + CartesianIndex(0, -1) end
@inline function right(p::CartesianIndex) return p + CartesianIndex(0, 1) end


const open  = Dict('|' => (above, below), '-' => (left, right), 'F' => (below, right), '7' => (below, left), 'L' => (above, right), 'J' => (above, left))
const costs = Dict(['|' => 2, '-' => 3, 'F' => 5, '7' => 7, 'L' => 11, 'J' => 13])


@inline function connects_to_open(p::CartesianIndex, m::Matrix{Char})
    u, d, l, r = getpos(above(p), m), getpos(below(p), m), getpos(left(p), m), getpos(right(p), m)
    return u ∈ "|F7" || d ∈ "|JL" || l ∈ "-LF" || r ∈ "-7J"
end


@inline function points_at(q::CartesianIndex, p::CartesianIndex, m::Matrix{Char})
    c = getpos(q, m)
    return haskey(open, c) && any(f -> f(q) == p, open[c])
end

@inline function closes_loop(q::CartesianIndex, s::Char, m::Matrix{Char}, ends::Dict{CartesianIndex, CartesianIndex})
    n1, n2 = (f(q) for f ∈ open[s])
    return points_at(n1, q, m) && points_at(n2, q, m) && ends[n1] == n2
end


function repair!(p::CartesianIndex, m::Matrix{Char})
    u, d, l, r = getpos(above(p), m), getpos(below(p), m), getpos(left(p), m), getpos(right(p), m)
    u ∈ "#LJ-" && l ∈ "#7J|" && (m[p] = 'F'; return true)
    d ∈ "#7F-" && l ∈ "#7J|" && (m[p] = 'L'; return true)
    u ∈ "#LJ-" && r ∈ "#FL|" && (m[p] = '7'; return true)
    d ∈ "#7F-" && r ∈ "#LF|" && (m[p] = 'J'; return true)
    l ∈ "#7J|" && r ∈ "#FL|" && (m[p] = '|'; return true)
    u ∈ "#LJ-" && d ∈ "#F7-" && (m[p] = '-'; return true)
    u ∈ "F7|"  && d ∈ "LJ|"  && (m[p] = '|'; return true)
    l ∈ "FL-"  && r ∈ "7J-"  && (m[p] = '-'; return true)
    l ∈ "FL-"  && d ∈ "LJ|"  && (m[p] = '7'; return true)
    r ∈ "7J-"  && d ∈ "LJ|"  && (m[p] = 'F'; return true)
    l ∈ "FL-"  && u ∈ "F7|"  && (m[p] = 'J'; return true)
    r ∈ "7J-"  && u ∈ "F7|"  && (m[p] = 'L'; return true)
    return false
end

function test_placement(p::CartesianIndex, c::Char, m::Matrix{Char}, ends)
    u, d, l, r = getpos(above(p), m), getpos(below(p), m), getpos(left(p), m), getpos(right(p), m)
    early = closes_loop(p, c, m, ends) && count(==('.'), m) > 1
    c == '|' && return u ∈ "|F7." && d ∈ "|JL." && l ∈ "#|7J." && r ∈ "#|FL." && !early
    c == '-' && return l ∈ "-FL." && r ∈ "-7J." && u ∈ "#-JL." && d ∈ "#-F7." && !early
    c == 'F' && return r ∈ "-7J." && d ∈ "|JL." && l ∈ "#|7J." && u ∈ "#JL-." && !early
    c == '7' && return l ∈ "-FL." && d ∈ "|JL." && r ∈ "#|FL." && u ∈ "#JL-." && !early
    c == 'J' && return u ∈ "|F7." && l ∈ "-FL." && r ∈ "#|FL." && d ∈ "#F7-." && !early
    c == 'L' && return u ∈ "|F7." && r ∈ "-7J." && l ∈ "#|7J." && d ∈ "#-F7." && !early
    return false
end

function get_segment_ends(m::Matrix{Char})
    ends = Dict{CartesianIndex, CartesianIndex}()
    seen = Set{CartesianIndex}()
    for p ∈ CartesianIndices(m)
        (!haskey(open, m[p]) || p ∈ seen) && continue
        found = Vector{CartesianIndex}()
        queue = [p]
        push!(seen, p)
        while !isempty(queue)
            c = pop!(queue)
            for f ∈ open[m[c]]
                n = f(c)
                if points_at(n, c, m)
                    n ∉ seen && (push!(seen, n); push!(queue, n))
                else
                    push!(found, c)
                end
            end
        end
        (length(found) == 2) && (ends[found[1]] = found[2]; ends[found[2]] = found[1])
    end
    return ends
end


function place!(q::CartesianIndex, s::Char, m::Matrix{Char}, ends::Dict{CartesianIndex, CartesianIndex})
    m[q] = s
    ns = [f(q) for f ∈ open[s] if points_at(f(q), q, m)]
    if isempty(ns)
        ends[q] = q
    elseif length(ns) == 1
        n = ns[1]
        far = ends[n]
        delete!(ends, n)
        ends[q] = far
        ends[far] = q
    else
        n1, n2 = ns
        a, b = ends[n1], ends[n2]
        delete!(ends, n1)
        delete!(ends, n2)
        (a != n2) && (ends[a] = b; ends[b] = a)
    end
    return ends
end


function repair!(m::Matrix{Char}, ends::Dict{CartesianIndex, CartesianIndex})
    changed = true
    while changed
        changed = false
        for p ∈ CartesianIndices(m)
            !(m[p] == '.' && dof(p, m) <= 2 && repair!(p, m)) && continue
            s = m[p]
            m[p] = '.'
            (closes_loop(p, s, m, ends) && count(==('.'), m) > 1) && return false
            place!(p, s, m, ends)
            changed = true
        end
    end
    return true
end


function part_one(m::Matrix{Char})
    while any([repair!(p, m) for p ∈ CartesianIndices(m) if m[p] == '.' && dof(p, m) <= 2]) end
    res = sum([c * (y + (x - 1) * 1000) for (e, c) ∈ costs for (y, x) ∈ Tuple.(findall(f -> f == e, m))])
    @assert(res == 7975420938)
    println("Part One: $res")
end


function part_two(m::Matrix{Char})
    function inner(m, ends)
        !repair!(m, ends) && return nothing
        (count(==('.'), m) == 0) && return isempty(ends) ? m : nothing
        p = findfirst(f -> m[f] == '.' && connects_to_open(f, m), CartesianIndices(m))
        isnothing(p) && return nothing
        for s ∈ "|-F7JL"
            !test_placement(p, s, m, ends) && continue
            mm, ee = copy(m), copy(ends)
            place!(p, s, mm, ee)
            r = inner(mm, ee)
            !isnothing(r) && return r
        end
        return nothing
    end
    M = inner(m, get_segment_ends(m))
    res = sum([c * (y + (x - 1) * 1000) for (e, c) ∈ costs for (y, x) ∈ Tuple.(findall(f -> f == e, M))])
    @assert(res == 8776924393)
    println("Part Two: $res")
end


data = read_data("./Day09 - Peaceful Parlor/data.txt")

part_one(data)
part_two(data)