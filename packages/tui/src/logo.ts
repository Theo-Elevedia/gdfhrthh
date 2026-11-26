const E = ["█▀▀▀▀", "█▀▀  ", "█▄▄▄▄"]
const L = ["█    ", "█    ", "█▄▄▄▄"]
const V = ["█   █", "█   █", " ▀▄▀ "]
const D = ["█▀▀▄ ", "█  █ ", "█▄▄▀ "]
const I = ["███  ", " █   ", "███  "]
const A = ["▄▀▀▄ ", "█▀▀█ ", "█  █ "]

const word = (letters: string[][]) =>
  [0, 1, 2].map((row) => letters.map((letter) => letter[row]).join(" "))

const left = word([E, L, E, V, E])
const right = word([D, I, A])
const blank = (width: number) => " ".repeat(width)

export const logo = {
  left: [blank(left[0].length), ...left],
  right: [blank(right[0].length), ...right],
}

export const go = {
  left: ["  ", "  ", "  "],
  right: ["    ", "█▀▀▀", "█▀▀ ", "█▄▄▄"],
}
