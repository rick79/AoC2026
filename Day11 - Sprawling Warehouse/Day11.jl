function read_data(path::String)
    ops = Vector{Tuple{Char, Int, Char, Int}}()
    for line ∈ readlines(path)
        parts = split(line, " ", keepempty = false)
        operator = parts[4][1]
        value = parse(Int, parts[ operator == '+' ? 5 : 3 ])
        cmpop = length(parts) > 5 ? parts[8][1] : Char(0)
        cmpval = length(parts) > 5 ? parse(Int, parts[9]) : 0
        push!(ops, (operator, value, cmpop, cmpval))
    end
    return ops
end


function part_one(ops::Vector{Tuple{Char, Int, Char, Int}})
    acc = 2026
    for op ∈ ops
        !((op[3] == '<' && acc < op[4]) || (op[3] == '>' && acc > op[4]) ||op[3] == Char(0)) && continue
        (op[1] == '-') && (acc = -acc)
        acc += op[2]
    end
    @assert(acc == 114416610143)
    println("Part One: $acc")
end


function part_two(ops::Vector{Tuple{Char, Int, Char, Int}})
    ranges = [(2026, 2026)]
    for op ∈ reverse(ops)
        newranges = Vector{Tuple{Int, Int}}()
        for r ∈ ranges
            rb = op[1] == '-' ? (op[2] - r[2], op[2] - r[1]) : (r[1] - op[2], r[2] - op[2])
            if op[3] == Char(0)
                push!(newranges, rb)
            elseif op[3] == '<'
                rb[1] < op[4] && push!(newranges, (rb[1], min(rb[2], op[4] - 1)))
                r[2] >= op[4] && push!(newranges, (max(r[1], op[4]), r[2]))
            elseif op[3] == '>'
                rb[2] > op[4] && push!(newranges, (max(rb[1], op[4] + 1), rb[2]))
                r[1] <= op[4] && push!(newranges, (r[1], min(r[2], op[4])))
            end
        end
        ranges = Vector{Tuple{Int, Int}}()
        for r ∈ sort(newranges)
            if !isempty(ranges) && r[1] <= ranges[end][2] + 1
                ranges[end] = (ranges[end][1], max(ranges[end][2], r[2]))
            else
                push!(ranges, r)
            end
        end

    end
    res = sum([range[2] - range[1] + 1 for range ∈ ranges])
    @assert(res == 192157933204408)
    println("Part Two: $res")
end


data = read_data("./Day11 - Sprawling Warehouse/data.txt")
part_one(data)
part_two(data)