function read_data(path::String)
    lines = readlines(path)
    return [lines[y][x] for y ∈ eachindex(lines), x ∈ eachindex(lines[1])]
end

function frame(m::Matrix{Char})
    m = hcat(fill('#', (last(axes(m, 2)), 1)), m, fill('#', (last(axes(m, 2)), 1)))
    m = vcat(fill('#', (1, last(axes(m, 1)) + 2)), m, fill('#', (1, last(axes(m, 1)) + 2)))
    return m
end

function canconnect(y, x, c, m::Matrix{Char})
    (c == 'F') && (return m[y, x + 1] ∉ ['#', '|', 'L', 'F']) && (m[y + 1, x] ∉ ['#', '7', '-', 'F'])
    (c == '7') && (return m[y, x - 1] ∉ ['#', '|', 'J', '7']) && (m[y + 1, x] ∉ ['#', '7', '-', 'F'])
    (c == 'L') && (return m[y, x + 1] ∉ ['#', '|', 'L', 'F']) && (m[y - 1, x] ∉ ['#', 'L', '-', 'J'])
    (c == 'J') && (return m[y, x - 1] ∉ ['#', '|', 'J', '7']) && (m[y - 1, x] ∉ ['#', 'L', '-', 'J'])
    (c == '-') && (return m[y, x + 1] ∉ ['#', '|', 'L', 'F']) && (m[y, x - 1] ∉ ['#', '7', '|', 'J'])
    (c == '|') && (return m[y + 1, x] ∉ ['#', '-', '7', 'F']) && (m[y - 1, x] ∉ ['#', '-', 'L', 'J'])    
    return false
end

function dof(y::Int, x::Int, m::Matrix{Char})
    d = 0
    (m[y - 1, x] == '.') && (d += 1)
    (m[y + 1, x] == '.') && (d += 1)
    (m[y, x - 1] == '.') && (d += 1)
    (m[y, x + 1] == '.') && (d += 1)
    return d
end

function repair(y::Int, x::Int, m::Matrix{Char})
    (m[y - 1, x] ∈ ['#', 'L', 'J', '-'] && m[y, x - 1] ∈ ['#', '7', 'J', '|'] && canconnect(y, x, 'F', m)) && (return (true, (setindex!(m, 'F', y, x))))
    (m[y + 1, x] ∈ ['#', '7', 'F', '-'] && m[y, x - 1] ∈ ['#', '7', 'J', '|'] && canconnect(y, x, 'L', m)) && (return (true, (setindex!(m, 'L', y, x))))
    (m[y - 1, x] ∈ ['#', 'L', 'J', '-'] && m[y, x + 1] ∈ ['#', 'F', 'L', '|'] && canconnect(y, x, '7', m)) && (return (true, (setindex!(m, '7', y, x))))
    (m[y + 1, x] ∈ ['#', '7', 'F', '-'] && m[y, x + 1] ∈ ['#', 'L', 'F', '|'] && canconnect(y, x, 'J', m)) && (return (true, (setindex!(m, 'J', y, x))))
    (m[y, x - 1] ∈ ['#', '7', 'J', '|'] && m[y, x + 1] ∈ ['#', 'F', 'L', '|'] && canconnect(y, x, '|', m)) && (return (true, (setindex!(m, '|', y, x))))
    (m[y - 1, x] ∈ ['#', 'L', 'J', '-'] && m[y + 1, x] ∈ ['#', 'F', '7', '-'] && canconnect(y, x, '-', m)) && (return (true, (setindex!(m, '-', y, x))))
    (m[y - 1, x] ∈ ['F', '7', '|'] && m[y + 1, x] ∈ ['L', 'J', '|'] && canconnect(y, x, '|', m)) && (return (true, (setindex!(m, '|', y, x))))
    (m[y, x - 1] ∈ ['F', 'L', '-'] && m[y, x + 1] ∈ ['7', 'J', '-'] && canconnect(y, x, '-', m)) && (return (true, (setindex!(m, '-', y, x))))
    (m[y, x - 1] ∈ ['F', 'L', '-'] && m[y + 1, x] ∈ ['L', 'J', '|'] && canconnect(y, x, '7', m)) && (return (true, (setindex!(m, '7', y, x))))
    (m[y, x + 1] ∈ ['7', 'J', '-'] && m[y + 1, x] ∈ ['L', 'J', '|'] && canconnect(y, x, 'F', m)) && (return (true, (setindex!(m, 'F', y, x))))
    (m[y, x - 1] ∈ ['F', 'L', '-'] && m[y - 1, x] ∈ ['F', '7', '|'] && canconnect(y, x, 'J', m)) && (return (true, (setindex!(m, 'J', y, x))))
    (m[y, x + 1] ∈ ['7', 'J', '-'] && m[y - 1, x] ∈ ['F', '7', '|'] && canconnect(y, x, 'L', m)) && (return (true, (setindex!(m, 'L', y, x))))
    return (false, m)
end

function cost(m::Matrix{Char})
    return sum([c * (1 + y - 2 + (x - 2) * 1000) for (e, c) ∈ [('|', 2), ('-', 3), ('F', 5), ('7', 7), ('L', 11), ('J', 13)] for (y, x) ∈ Tuple.(findall(f -> f == e, m))])
end

function part_one(m::Matrix{Char})
    h = last(axes(m, 1))
    w = last(axes(m, 2))
    changed = 1
    while changed > 0
        changed = 0
        for y ∈ 2:(h - 1), x ∈ 2:(w - 1)
            (m[y, x] == '.' && dof(y, x, m) <= 2) && ((c, m) = repair(y, x, m); c && (changed += 1))
        end
    end
    res = cost(m)
    @assert(res == 7975420938)
    println("Part One: $res")
end


data = read_data("./Day09 - Peaceful Parlor/data.txt")
data = frame(data)
part_one(data)

