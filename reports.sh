
#!/bin/bash

# Employee Attendance Tracker

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
FILE="$SCRIPT_DIR/attendance.csv"

if [ ! -f "$FILE" ]; then
    echo "Error: attendance.csv not found!"
    exit 1
fi

echo "       EMPLOYEE ATTENDANCE REPORT"
date
echo ""

awk -F, '

NR == 1 { next }

{
    # Remove extra spaces
    for(i=1; i<=NF; i++)
        gsub(/^[ \t]+|[ \t]+$/, "", $i)

    if(NF != 4 || $1 == "" || $2 == "")
        next

    records++
    employees[$1] = 1

    # Missing checkout
    if($4 == "" || $4 == "-") {
        missing++
        missingList = missingList $1 " | " $2 "\n"
    }

    # Check valid time format
    if($3 !~ /^([01][0-9]|2[0-3]):[0-5][0-9]$/)
        next

    split($3,a,":")
    start = a[1]*60 + a[2]

    # Late arrivals
    if(start > 555) {
        late++
        lateList = lateList $1 " | " $2 " | " $3 "\n"
    }

    # Check valid checkout
    if($4 !~ /^([01][0-9]|2[0-3]):[0-5][0-9]$/)
        next

    split($4,b,":")
    finish = b[1]*60 + b[2]

    if(finish <= start)
        next

    hours = (finish-start)/60

    # Overtime
    if(hours > 8)
        overtimeList = overtimeList $1 " | " $2 " | " hours " hours\n"

    # Long shifts
    if(hours > 12)
        longList = longList $1 " | " $2 " | " hours " hours\n"

    # Early checkout
    if(finish < 1020)
        earlyList = earlyList $1 " | " $2 " | " $4 "\n"

    # Short shifts
    if(hours < 6)
        shortList = shortList $1 " | " $2 " | " hours " hours\n"
}

END {
    for(e in employees)
        total++

    print "1. GENERAL SUMMARY"
    print "Total attendance records:", records
    print "Total employees:", total
    print "Late arrivals:", late
    print "Missing checkouts:", missing

    print "\n2. LATE ARRIVALS (After 09:15 AM)"
    printf "%s", lateList

    print "\n3. OVERTIME (More than 8 hours)"
    printf "%s", overtimeList

    print "\n4. LONG SHIFTS (More than 12 hours)"
    printf "%s", longList

    print "\n5. EARLY CHECKOUTS (Before 05:00 PM)"
    printf "%s", earlyList

    print "\n6. SHORT SHIFTS (Less than 6 hours)"
    printf "%s", shortList

    print "\n7. MISSING CHECKOUTS"
    printf "%s", missingList

    print "\n          REPORT COMPLETE"
}
' "$FILE"

