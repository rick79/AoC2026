# Day 3: Foggy Forest

The train comes to a stop in a large, misty forest. The Elves are here for petrichor, and they need the highest quality petrichor possible. The best **petrichor** comes from natural forests, but the Elves are having trouble remembering whether this part of the forest is natural or artificial.

The local afforestation protocols call for trees in artificial forests to be somewhat evenly spaced, causing them to sometimes appear in predictable arrangements. Even if the forest has been left unattended for a while, these predictable arrangements can sometimes still be detected.

That's where you come in. The Elves hand you a map of all of the trees in the area (your puzzle input).

The map is a grid where each position either contains a tree (`#`) or just ground (`.`). Your job is to count the number of times that four trees occur exactly at the four corners of a grid-aligned square.

For example, each of these small maps contains one square:

```
#...#
.....
.....
.....
#...#
```
```
.#..#
.....
.....
.#..#
.....
```
```
.....
.....
.##..
.##..
.....
```
```
#.###
.##.#
##.##
.#.#.
.##.#
```

These maps each contain two squares:
```
#..#
.##.
.##.
#..#
```
```
#...#
.....
..#.#
.....
#.#.#
```
```
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
```
```
.##..
.##.#
.....
#.##.
..##.
```

This map contains **`5`** squares (four small and one large):
```
#.#.#
.....
#.#.#
.....
#.#.#
```

This map contains **`30`** squares:
```
#####
#####
#####
#####
#####
```

Analyze your map of all the trees in the area. **How many squares does the map contain?**

Your puzzle answer was `361`.

## Part Two

As you're finishing your analysis, one of the Elves points out that the local afforestation protocols don't actually require that the trees be planted in a grid-aligned way. The resulting squares might be **rotated**!

Your job is once again to count squares, but now, you'll need to include squares at any rotation. For example, these maps each contain one square:

```
#...#
.....
.....
.....
#...#
```
```
.#...
....#
.....
#....
...#.
```
```
..#..
.....
#...#
.....
..#..
```
```
....#..
.......
#......
.......
......#
.......
..#....
```

These maps each contain **`6`** squares (four small squares, a medium square, and a large square):
```
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
```
```
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
```

This map contains **`5`** squares:
```
#.###
.##.#
##.##
.#.#.
.##.#
```

This map contains **`196`** squares:
```
#######
#######
#######
#######
#######
#######
#######
```

Analyze your map again. Allowing for rotated squares, **how many squares does the map contain?**

Your puzzle answer was `1880`.

**Both parts of this puzzle are complete! They provide two gold stars: \*\***

## My solutions
### Part one
Find each tree `#` (we need all of them since a tree can be a part of several squares, even if we could disregard trees at the right and bottom edges). For each `#` locate all trees in the same row to the right. Each of these are possible square corners where the distance between the original `#` and the found `#` is the length of the square edges. With this information it is easy to check if there are lower left and right corners for the square present in the map.

### Part two
In part two the squares can also be rotated by any angle. Since we are living in a grid (and the examples use a special way of rotating squares) we can assume that we are working with a Manhattan geometry. The distance between trees are given by `[y2 - y1] + |x2 - x1|` and the rotation by the difference in y position (the only angles we are interested in are those that match with the grid coordinates). So to find all squares loop through each tree, look for trees below and to the right to find possible corner trees. For each possible corner tree calculate the positions for the two remaining corners and check if there are trees there. Pretty much the same solution as for part one with a different distance metric and adding the rotation angle.