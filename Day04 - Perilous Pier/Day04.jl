function read_data(path::String)
    return readlines(path)
end

function mcmp(code::String, n::Int)
    pattern = fill('?', n)
    for i ∈ 0:(length(code) - 1)
        ii = (i % n) + 1
        (pattern[ii] == '?') && (pattern[ii] = code[i + 1])
        (code[i + 1] != '?' && pattern[ii] != code[i + 1]) && return false
    end
    return true
end

function part_one(codes::Vector{String})
    res = 0
    for code ∈ codes
        for n ∈ eachindex(code)
            if mcmp(code, n)
                res += n
                break
            end
        end
    end
    @assert(res == 7964)
    println("Part One: $res")
end

function part_two(codes::Vector{String})
    res = 0
    longcode = join(codes)
    for n ∈ eachindex(longcode) 
        if mcmp(longcode, n)
            res += n
            break
        end
    end
    @assert(res == 1579)
    println("Part One: $res")
end

data = read_data("./Day04 - Perilous Pier/data.txt")
part_one(data)
part_two(data)


