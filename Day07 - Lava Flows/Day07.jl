using RowEchelon

function read_data(path::String)
    instructions = Vector{Vector{Any}}()
    lines = readlines(path)
    for line ∈ lines
        s = split(line, [' ', ','])
        contains(line, "is at") && push!(instructions, ["at", string(s[1]), parse(Int, s[end-1]), parse(Int, s[end])])
        contains(line, "from") && push!(instructions, ["from", string(s[1]), string(s[end]), parse(Int, s[3]), parse(Int, s[4])])
        contains(line, "between") && push!(instructions, ["between", string(s[1]), string(s[end-2]), string(s[end])])
        
    end
    return instructions
end

function part_one(instructions::Vector{Vector{Any}})
    locations = Dict{String, Tuple{Int, Int}}()

    function inner(n::String)
        i = findfirst(f -> f[2] == n, instructions)
        ins = instructions[i]
        if ins[1] == "at"
            return (locations[n] = (ins[3], ins[4]))
        elseif ins[1] == "from"
            if haskey(locations, ins[3])
                (y, x) = (locations[ins[3]][1] + ins[4], locations[ins[3]][2] + ins[5])
                return (locations[n] = (y, x))
            else
                p = inner(ins[3])
                (y, x) =  (p[1] + ins[4], p[2] + ins[5])
                return (locations[n] = (y, x))
            end
        elseif ins[1] == "between"
            y1 = x1 = y2 = x2 = 0
            (y1, x1) = haskey(locations, ins[3]) ? locations[ins[3]] : inner(ins[3])
            (y2, x2) = haskey(locations, ins[4]) ? locations[ins[4]] : inner(ins[4])
            return (locations[n] = ((y1 + y2) ÷ 2, (x1 + x2) ÷ 2))
        end
    end

    res = inner("SHOVEL")
    #@assert(res[1] == 18515 && res[2] ==12864)
    println("Part One: $(res[1]),$(res[2])")
end

function part_two(instructions::Vector{Vector{Any}})
    V = Dict{String, Int}()
    idc = 1
    for ins ∈ instructions
        (ins[1] == "at" && !haskey(V, ins[2])) && (V[ins[2]] = idc; idc += 1)
        (ins[1] == "from" && !haskey(V, ins[2])) && (V[ins[2]] = idc; idc += 1)
        (ins[1] == "from" && !haskey(V, ins[3])) && (V[ins[3]] = idc; idc += 1)
        (ins[1] == "between" && !haskey(V, ins[2])) && (V[ins[2]] = idc; idc += 1)
        (ins[1] == "between" && !haskey(V, ins[3])) && (V[ins[3]] = idc; idc += 1)
        (ins[1] == "between" && !haskey(V, ins[4])) && (V[ins[4]] = idc; idc += 1)
    end
    n = maximum(values(V))
    m = length(instructions)
    My = fill(0.0, (m, n + 1))
    Mx = fill(0.0, (m, n + 1))
    
    for (i, ins) ∈ enumerate(instructions)
        if ins[1] == "at"
            My[i, V[ins[2]]] = 1
            Mx[i, V[ins[2]]] = 1
            My[i, end] = ins[3]
            Mx[i, end] = ins[4]
        end
        if ins[1] == "from"
            My[i, V[ins[2]]] = 1
            Mx[i, V[ins[2]]] = 1
            My[i, V[ins[3]]] = -1
            Mx[i, V[ins[3]]] = -1
            My[i, end] = ins[4]
            Mx[i, end] = ins[5]
        end
        if ins[1] == "between"
            My[i, V[ins[2]]] = 2
            Mx[i, V[ins[2]]] = 2
            My[i, V[ins[3]]] = -1
            Mx[i, V[ins[3]]] = -1
            My[i, V[ins[4]]] = -1
            Mx[i, V[ins[4]]] = -1
        end
    end

    (Ry, Py) = rref_with_pivots(My)
    (Rx, Px) = rref_with_pivots(Mx)
    i = findfirst(f -> f == V["X"], Py)
    y = round(Int, Ry[i, end])
    x = round(Int, Rx[i, end])
    @assert(y == 11803 && x == 12166)
    println("Part Two: $y,$x")

end

data = read_data("./Day07 - Lava Flows/data.txt")
part_one(data)
part_two(data)