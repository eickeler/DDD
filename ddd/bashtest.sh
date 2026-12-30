#!/bin/bash
# Bash test

#--------------------------------------------------------------------------
# This script defines some variables and functions that may be
# examined using DDD with the Bash debugger:
#
#     ddd bashtest.sh            (or: ddd --bashdb bashtest.sh)
#
# Things to try: breakpoints in the functions (set them by line:
# a function name is unknown until its definition has run),
# Step/Next/Finish,
# Up/Down in fibonacci(), displays of the arrays, a breakpoint
# condition in loop_test (e.g. `$k -eq 3').
#--------------------------------------------------------------------------

a_global=42                     # Place watchpoints on this one
greeting="Hello, world"         # A string with blanks
declare -i counter=0            # An integer variable
declare -r pi_approx="3.14159"  # A read-only variable
export DDD_TEST_VAR="exported"  # An environment variable

#--------------------------------------------------------------------------
string_test()
{
    local first="Data Display"
    local second="Debugger"
    local both="$first $second"
    local upper="${both^^}"
    local length=${#both}
    local quoted='single "quoted" string'

    echo "$both ($length characters) -- $upper"
    echo "$quoted"
}

array_test()
{
    local -a days=(Sun Mon Tue Wed Thu Fri Sat)
    local -a numbers=(1 2 3 4 5)
    local -a sparse
    sparse[1]="one"
    sparse[10]="ten"
    sparse[100]="hundred"

    numbers[0]=99
    numbers+=(6 7)

    echo "${#days[@]} days, first is ${days[0]}, last is ${days[-1]}"
    echo "numbers: ${numbers[*]}"
    echo "sparse indices: ${!sparse[*]}"
}

assoc_test()
{
    local -A color=([red]=1 [green]=2 [blue]=3)
    local -A weird=([with blank]="value 1" [2KeyStartsWithDigit]="value 2")

    color[red]=5
    color[green]=7

    local key
    for key in "${!color[@]}"; do
        echo "color[$key] = ${color[$key]}"
    done
    echo "weird: ${weird[with blank]}, ${weird[2KeyStartsWithDigit]}"
}

# Recursion through $(...): each level runs in its own subshell.
# For a call stack within one process, see fibonacci().
factorial()
{
    local n=$1
    if (( n <= 1 )); then
        echo 1
    else
        local sub
        sub=$(factorial $(( n - 1 )))
        echo $(( n * sub ))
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
    echo "sum = $sum, counter = $counter, a_global = $a_global"
}

arith_test()
{
    local -i x=7
    local -i y=3
    local -i quot=x/y
    local -i rem=x%y
    local -i pow=x**y
    local hex=$(( 16#ff ))

    echo "$x / $y = $quot rest $rem, $x ** $y = $pow, 16#ff = $hex"
}

io_test()
{
    # Only if we can ask somebody
    [[ -t 0 ]] || return 0

    local name
    read -r -p "What's your name? " name
    echo "Hello, $name!"
}

#--------------------------------------------------------------------------
main()
{
    local i=42

    string_test
    i=$(( i + 1 ))

    array_test
    i=$(( i + 1 ))

    assoc_test
    i=$(( i + 1 ))

    echo "5! = $(factorial 5)"
    i=$(( i + 1 ))

    fibonacci 6
    echo "fib(6) = $fib_result"
    i=$(( i + 1 ))

    loop_test
    i=$(( i + 1 ))

    arith_test
    i=$(( i - 1 ))

    io_test

    return 0
}

main "$@"
