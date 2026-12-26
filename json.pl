% Json Grammar:

ws --> "".

ws -->
    (  [20]
    ;  [10]
    ;  [13]
    ;  [9]
    ).


sign --> "".

sign -->
    (  "+"
    ;  "-"
    ).


exponent --> "".

exponent -->
    (  "E"
    ;  "e"
    ),
    sign,
    digits.


fraction --> "".

fraction -->
    ".",
    digits.


onenine -->
    "1"
    ; "2"
    ; "3"
    ; "4"
    ; "5"
    ; "6"
    ; "7"
    ; "8"
    ; "9".

digit -->
    "0"
    ; onenine.


digits --> digit.

digits -->
    digit,
    digits.


integer --> digit.

integer -->
    onenine,
    digits.

integer -->
    "-",
    digit.

integer -->
    "-",
    onenine,
    digits.


number -->
    integer,
    fraction,
    exponent.


hex --> digit.

hex -->
    "A"
    ; "B"
    ; "C"
    ; "D"
    ; "E"
    ; "F".

hex -->
    "a"
    ; "b"
    ; "c"
    ; "d"
    ; "e"
    ; "f".


escape -->
    "\""
    ; "\\"
    ; "/"
    ; "b"
    ; "f"
    ; "n"
    ; "r"
    ; "t"
    ; ("u", hex, hex, hex, hex).


character --> "c".

character -->
    "\\",
    escape.


characters --> "".

characters -->
    character,
    characters.


string -->
    "\"",
    characters,
    "\"".

element -->
    ws,
    value,
    ws.


elements --> element.

elements -->
    element,
    ",",
    elements.


array -->
    "[",
    ws,
    "]".

array -->
    "[",
    elements,
    "]".


member -->
    ws,
    string,
    ws,
    ":",
    element.


members --> member.

members -->
    member,
    ",",
    members.


object -->
    "{",
    ws,
    "}".

object -->
    "{",
    members,
    "}".


value -->
    object
    ; array
    ; string
    ; number
    ; "true"
    ; "false"
    ; "null".

json --> element.
