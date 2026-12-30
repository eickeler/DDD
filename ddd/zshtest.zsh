#!/bin/zsh
# Zsh test

#--------------------------------------------------------------------------
# This script defines some variables and functions that may be
# examined using DDD with the Zsh debugger:
#
#     ddd zshtest.zsh            (or: ddd --zshdb zshtest.zsh)
#
# Things to try: breakpoints in the functions (set them by line:
# a function name is unknown until its definition has run),
# Step/Next/Finish,
# Up/Down in fibonacci(), displays of the arrays, a breakpoint
# condition in loop_test (e.g. `$k -eq 3').
#
# Unlike Bash, Zsh arrays start at index 1, and Zsh has floating
# point variables.
#--------------------------------------------------------------------------

a_global=42                     # Place watchpoints on this one
greeting="Hello, world"         # A string with blanks
typeset -i counter=0            # An integer variable
typeset -F 5 pi=3.14159         # A floating point variable
typeset -r answer=42            # A read-only variable
export DDD_TEST_VAR="exported"  # An environment variable

#--------------------------------------------------------------------------
string_test()
{
    local first="Data Display"
    local second="Debugger"
    local both="$first $second"
    local upper="${(U)both}"
    local length=${#both}
    local quoted='single "quoted" string'

    print -r -- "$both ($length characters) -- $upper"
    print -r -- "$quoted"
}

array_test()
{
    local -a days=(Sun Mon Tue Wed Thu Fri Sat)
    local -a numbers=(1 2 3 4 5)

    numbers[1]=99               # Zsh arrays start at 1
    numbers+=(6 7)
    local -a sorted=(${(On)numbers})   # Numerically, descending

    print -r -- "${#days} days, first is $days[1], last is $days[-1]"
    print -r -- "numbers: $numbers"
    print -r -- "sorted reverse: $sorted"
}

assoc_test()
{
    local -A color
    color=(red 1 green 2 blue 3)
    local -A weird
    weird=("with blank" "value 1" 2KeyStartsWithDigit "value 2")

    color[red]=5
    color[green]=7

    local key
    for key in ${(ko)color}; do
        print -r -- "color[$key] = $color[$key]"
    done
    print -r -- "weird: $weird[with blank], $weird[2KeyStartsWithDigit]"
}

# Recursion through $(...): each level runs in its own subshell.
# For a call stack within one process, see fibonacci().
factorial()
{
    local n=$1
    if (( n <= 1 )); then
        print 1
    else
        local sub
        sub=$(factorial $(( n - 1 )))
        print $(( n * sub ))
    fi
}

# Recursion without subshells: the whole stack stays in one process
fib_result=0
fibonacci()
{
    local n=$1
    if (( n < 2 )); then
        fib_result=$n
        return
    fi
    fibonacci $(( n - 1 ))
    local a=$fib_result
    fibonacci $(( n - 2 ))
    fib_result=$(( a + fib_result ))
}

loop_test()
{
    local k
    local sum=0
    for (( k = 0; k < 10; k++ )); do
        sum=$(( sum + k ))
        counter+=1
        a_global=$(( a_global + 1 ))
    done
    print -r -- "sum = $sum, counter = $counter, a_global = $a_global"
}

float_test()
{
    local -F 3 radius=2.5
    local -F 3 area=$(( pi * radius ** 2 ))
    local -E sci=$(( 1.0 / 3 ))

    print -r -- "area = $area, 1/3 = $sci"
}

tied_test()
{
    # A scalar and an array tied together, like $PATH and $path
    local -T DIRS dirs
    dirs=(/usr/bin /bin /usr/local/bin)

    print -r -- "DIRS = $DIRS"
}

io_test()
{
    # Only if we can ask somebody
    [[ -t 0 ]] || return 0

    local name
    read -r "name?What's your name? "
    print -r -- "Hello, $name!"
}

#--------------------------------------------------------------------------
main()
{
    local i=42

    string_test
    (( i++ ))

    array_test
    (( i++ ))

    assoc_test
    (( i++ ))

    print -r -- "5! = $(factorial 5)"
    (( i++ ))

    fibonacci 6
    print -r -- "fib(6) = $fib_result"
    (( i++ ))

    loop_test
    (( i++ ))

    float_test
    (( i++ ))

    tied_test
    (( i-- ))

    io_test

    return 0
}

main "$@"
