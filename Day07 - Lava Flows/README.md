# Day 7: Lava Flows

The Elves bring the train to a stop at the base of a large volcano. An entire barrel of **quantum uncertainty** has been buried here under the ash and volcanic rock for security reasons.

For additional security reasons (and definitely not just because the Elf responsible for bringing the shovel forgot to bring the shovel), the Elves didn't bring the shovel.

Fortunately, there is an emergency backup shovel nearby, which can be found by following the very convenient emergency backup shovel **location instructions** (your puzzle input) that one of the Elves keeps taped to the inside of his hat at all times.

The location instructions describe a set of **2D locations**, each named by a unique sequence of capital letters. The locations are described in the following ways:

- **`X is at 123,456`** means that location `X` is at coordinates `123,456`.
- **`Y is -2,+8 from X`** means that location `Y`'s coordinates can be found by starting at location `X` and then going `-2,+8` from there. (So, if `X` were at `123,456`, then `Y` would be at `121,464`.)
- **`Z is between X and Y`** means that location `Z` is exactly halfway between locations `X` and `Y`. (So, if `X` were at `123,456` and `Y` were at `121,464`, then `Z` would be at `122,460`.)

For example:
```
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
```

You can find the `SHOVEL` by following the instructions as necessary:

- `SHOVEL` is between `F` and `C`. `F` is at `9960,13817`, but `C` is unknown.
- `C is -91,+60 from D`, but the location of `D` is unknown.
- `D` is between `E` (at `10379,13888`) and `B` (unknown).
- `B is +17,-161` from `A` (which is at `10606,13707`). So, `B` must be at `10623,13546`.
- Now that `B` and `E` are known, `D` must be exactly halfway between them at `10501,13717`.
- That means `C` must be at `10410,13777` (`-91,+60` from `D`).
- Since `SHOVEL` is exactly halfway between `F` (`9960,13817`) and `C`, `SHOVEL` must be at `10185,13797`.

So, in this example, the `SHOVEL` is at **`10185,13797`**.

As he hands you the document from the inside of his hat, the Elf warns you to be careful; there are a lot of extra unrelated instructions in there for non-shovel things. **What are the coordinates of the SHOVEL?**

Your puzzle answer was `18515,12864`.

## Part Two

The Elves excitedly locate the shovel under a pile of excellent metamorphic rocks! Unfortunately, there's another problem.

As an even further layer of security, the Elves **also** don't actually know where the barrel of quantum uncertainty was buried.

Fortunately, the Elf who gave you the instructions remembers one important detail: they buried it under a giant `X`.

Check your location instructions again. What are the coordinates of the `X`?

Your puzzle answer was `11803,12166`.

**Both parts of this puzzle are complete! They provide two gold stars: \*\***

## My solution
### Part One
Just follow the path! Execute instruction after instruction using a simple recursive function while updating a table of locations. This works because there is a path from SHOVEL to known locations, but it will not work for any location.

### Part Two
This one was harder. The simple solution of chaning SHOVEL to X obviously did not work. Some instructions can be reversed (ie C is +1,-1 from D could become D is -1,+1 from C), but it seems unlikely to work for the between-instructions. The instruction set can be seen as a system of linear equations of the form A = y,x, B = A + y,x and 2A -B -C = 0. I tried Julias built in function for solving linear equations a = A\b where A is a matrix of coefficients, b the answers and a the solution. This did not work since the matrix is overdefined with more equations than unknowns. So I looked for a gaussian reduction function. It seems like Julia had one a while ago, but it was removed from base Julia. The removed function was still available in the RowEchelon package, so I used this instead of implementing gaussian elimination myself. After hunting down a few misstakes it worked. I am not happy about using an external package, so I will try to implement a row reduction function myself when given time.