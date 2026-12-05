function read_data(path::String)
    instructions = [String(s[2:(end-1)]) for s ∈ split(readline(path), " ", keepempty = false)]
    return instructions
end

function op(value::Int, instruction::String)
    oldval = value
    if instruction == "bksp"
        value = value ÷ 10
    elseif instruction == "oct"
        value = parse(Int, string(value, base = 8))
    elseif contains(instruction, "->")
        p = findfirst("->", instruction)
        value = parse(Int, replace(string(value), instruction[1:(p[1] - 1)] => instruction[(p[2] + 1):end]))
    elseif instruction[1] == '/'
        n = parse(Int, instruction[2:end])
        value = value ÷ n
    elseif instruction[1] == '*'
        n = parse(Int, instruction[2:end])
        value = value * n
    else
        n = parse(Int, instruction)
        value = (value == 0 ? n : value * 10 + n)
    end
    d = value > 0 ? Int(floor(log10(value))+1) : 1
    return d <= 4 ? value : oldval
end

function part_one(instructions::Vector{String})
    l = length(instructions)
    M = fill(0, (l, l, l))
    for i1 ∈ eachindex(instructions)
        v1 = op(0, instructions[i1])
        for i2 ∈ eachindex(instructions)
            v2 = op(v1, instructions[i2])
            for i3 ∈ eachindex(instructions)
                v3 = op(v2, instructions[i3])
                M[i1, i2, i3] = v3
            end
        end
    end
    res = sum(unique(M))
    @assert(res == 17676)
    println("Part One: $res")
end

function part_two(instructions::Vector{String})
    r = Set{Int}()
    que = [0]
    while !isempty(que)
        v = pop!(que)
        for i ∈ instructions
            nv = op(v, i)
            if nv != v && nv ∉ r
                push!(r, nv)
                push!(que, nv)
            end
        end
    end
    res = sum(r)
    @assert(res == 40180768)
    println("Part Two: $res")
end

data = read_data("./Day05 - Rhythmic Factory/data.txt")

part_one(data)
part_two(data)
