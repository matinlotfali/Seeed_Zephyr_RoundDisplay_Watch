#!/bin/bash

# Define variables for paths and files
PROJ_NAME="proj_name_1234"
EVALUATION_FOLDER="$PROJ_NAME/arch/src"
EVALUATION_IGNORE_FOLDER="test/"
MISRA_TOOL_FOLDER="tools/misra"
ALL_VIOLATIONS_FILE="$MISRA_TOOL_FOLDER/misra_c_2012_all_violations.txt"
ACTIVE_VIOLATIONS_FILE="$MISRA_TOOL_FOLDER/misra_c_2012_active_violations.txt"
SUPPRESSED_VIOLATIONS_FILE="$MISRA_TOOL_FOLDER/misra_c_2012_rules_suppressed.txt"
ALL_RULES_FILE="$MISRA_TOOL_FOLDER/misra_c_2012_rules_all.txt"
REPORT_VIOLATION_FILE="$MISRA_TOOL_FOLDER/misra_c_2012_violation_report.md"

# TODO: Remove ignore periphs dir until we add our own drivers
# IGNORE_DIR_PERIPHS="sys_tint/arch/src/tint/drvr/sequencer/phase_drive/periphs"

# Get information for the report header
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S %Z")
if [ -n "$GITHUB_REF_NAME" ]; then
    # Running in GitHub Actions
    GIT_TAG="${GITHUB_REF_NAME}"
    GIT_COMMIT="${GITHUB_SHA:0:7}"
    GIT_BRANCH="${GITHUB_REF_NAME}"
else
    # Running locally
    GIT_TAG=$(git describe --tags --exact-match 2>/dev/null || echo "N/A")
    GIT_COMMIT=$(git rev-parse --short HEAD 2>/dev/null || echo "Unknown")
    GIT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo "Unknown")
fi

# Find test and build artifact directories to ignore
IGNORE_FLAGS=""
for dir in $(find $EVALUATION_FOLDER -type d \( -name "test" -o -name "twister-out" \) 2>/dev/null); do
    IGNORE_FLAGS="$IGNORE_FLAGS -i $dir"
done


# Auto-discover all include directories within the project
INCLUDE_FLAGS=""
INC_DIRS=$(find $EVALUATION_FOLDER -type d -name "inc" 2>/dev/null)
for inc_dir in $INC_DIRS; do
    INCLUDE_FLAGS="$INCLUDE_FLAGS -I $inc_dir"
done

# Note: Zephyr SDK headers are intentionally excluded. Including them causes cppcheck to
# exceed its configuration limit (12 configs) due to Zephyr's complex #ifdef trees,
# which causes it to skip analysis of app source files entirely. Unresolved Zephyr
# symbols produce misra-config warnings which are suppressed below.

# Locate misra.py
MISRA_PY=$(find /usr -name "misra.py" -path "*/cppcheck/*" 2>/dev/null | head -1)
if [ -z "$MISRA_PY" ]; then
    echo "ERROR: misra.py not found. Install cppcheck with MISRA addon." >&2
    exit 1
fi

# Build comma-separated suppress-rules list from the suppressions file
SUPPRESS_RULES=$(grep "^misra-c2012-" "$SUPPRESSED_VIOLATIONS_FILE" | \
    sed 's/^misra-c2012-//' | sed 's/:.*//' | tr '\n' ',' | sed 's/,$//')

# Step 1: Generate cppcheck dump files (one pass, used for both runs)
cppcheck --dump \
        --language=c \
        --suppress=misra-config \
        $INCLUDE_FLAGS \
        $IGNORE_FLAGS \
        $EVALUATION_FOLDER 2>/dev/null

DUMP_FILES=$(find $EVALUATION_FOLDER -name "*.dump" 2>/dev/null)

# Step 2: Run misra.py WITHOUT suppressions (all violations)
python3 "$MISRA_PY" -q $DUMP_FILES >/dev/null 2>$ALL_VIOLATIONS_FILE

# Step 3: Run misra.py WITH suppress-rules (active violations only)
python3 "$MISRA_PY" -q --suppress-rules "$SUPPRESS_RULES" $DUMP_FILES >/dev/null 2>$ACTIVE_VIOLATIONS_FILE

# Clean up dump files
find $EVALUATION_FOLDER -name "*.dump" -o -name "*.ctu-info" | xargs rm -f

# Count suppressed rules  based on the two files for all violations and active violations
ALL_VIOLATIONS_COUNT=$(grep -c "misra-c2012-" $ALL_VIOLATIONS_FILE)
ACTIVE_VIOLATIONS_COUNT=$(grep -c "misra-c2012-" $ACTIVE_VIOLATIONS_FILE)
SUPPRESSED_VIOLATIONS=$((ALL_VIOLATIONS_COUNT - ACTIVE_VIOLATIONS_COUNT))

# This section iterates through the misra_c_2012_active_violations.txt file and creates a summary report
# summarizing the number of violations per rule and listing all violations in detail below the summary
{
    # Print the report header
    echo "MISRA C:2012 -- Compliance Report"
    echo "================================="
    echo "    Generated: $TIMESTAMP"
    echo "    Git Tag:   $GIT_TAG"
    echo "    Git Commit: $GIT_COMMIT"
    echo "    Git Branch: $GIT_BRANCH"
    echo ""
    echo ""

    # Outline the active violation summary and the number of active violations
    echo "MISRA C:2012 -- Active Violation Summary. Total Active Violations: $(grep -c "misra-c2012" $ACTIVE_VIOLATIONS_FILE)"
    echo "======================================================================"
    echo "    Rule  | Count | Rule Explanation"
    echo "    ------|-------|----------------------------------------------------------------------------------------------------------"
    grep "misra-c2012" $ACTIVE_VIOLATIONS_FILE | \
        sed 's/.*\(misra-c2012-[0-9.]*\).*/\1/' | \
        sort | uniq -c | \
        awk -v ALL_RULES_FILE="$ALL_RULES_FILE" '{
            rule = $2
            count = $1
            sub(/misra-c2012-/, "", rule)

            # Read explanations from the all rules file
            explanation = "Rule explanation not available"
            search_pattern = "misra-c2012-" rule

            # Search for the rule in the all rules file
            while ((getline line < ALL_RULES_FILE) > 0) {
                if (index(line, search_pattern) == 1) {
                    # Extract explanation part after " | " (handle variable spacing)
                    # Use regex to split on pipe with any amount of whitespace
                    if (match(line, / \| /)) {
                        explanation = substr(line, RSTART + RLENGTH)
                        break
                    }
                }
            }
            close(ALL_RULES_FILE)

            printf "    %-5s | %-5s | %s\n", rule, count, explanation
        }' | \
        sort -t'-' -k1 -n

    echo ""
    echo ""

    # Outline the suppressed rules and the number of violations suppressed for each rule.
    echo "MISRA C:2012 -- Suppressed Violation Summary. Total Suppressed Violations: $SUPPRESSED_VIOLATIONS"
    echo "=============================================================================="
    echo "    Rule  | Count | Level    | Rule Explanation and Rule Justification"
    echo "    ------|-------|----------|---------------------------------------------------------------------------------------"
    awk -v ALL_VIOLATIONS_FILE="$ALL_VIOLATIONS_FILE" -v ALL_RULES_FILE="$ALL_RULES_FILE" '
        /^# Level:/ {
            level = $3
            sub(/\.$/, "", level)  # Remove trailing period
        }
        /^# .*Justification:/ {
            justification = $0
            sub(/^# .*Justification: */, "", justification)
        }
        /^misra-c2012-/ {
            rule = $0
            sub(/misra-c2012-/, "", rule)
            sub(/:.*/, "", rule)

            # Count violations for this rule in the all violations file
            cmd = "grep -c \"misra-c2012-" rule "\" " ALL_VIOLATIONS_FILE " 2>/dev/null || echo 0"
            cmd | getline count
            close(cmd)

            # Get rule explanation from the all rules file
            rule_explanation = "Rule explanation not available"
            search_pattern = "misra-c2012-" rule
            while ((getline line < ALL_RULES_FILE) > 0) {
                if (index(line, search_pattern) == 1) {
                    if (match(line, / \| /)) {
                        rule_explanation = substr(line, RSTART + RLENGTH)
                        break
                    }
                }
            }
            close(ALL_RULES_FILE)

            printf "    %-5s | %-5s | %-8s | Rule: %s\n", rule, count, level, rule_explanation
            printf "%s | Justification: %s\n", "                            ", justification
        }
        ' $SUPPRESSED_VIOLATIONS_FILE
    echo ""
    echo ""

    # List active violations in detail below the summary
    echo "MISRA C:2012 -- Active Violation Details. Total Active Violations: $(grep -c "misra-c2012" $ACTIVE_VIOLATIONS_FILE)"
    echo "======================================================================"

    # Process each violation and add rule explanations using awk for better reliability
    awk -v rules_file="$ALL_RULES_FILE" '
    BEGIN {
        # Read all rule explanations into an array (POSIX-compatible)
        while ((getline line < rules_file) > 0) {
            if (match(line, /^misra-c2012-[0-9.]+[[:space:]]*\|/)) {
                tmp = substr(line, 1, RSTART + RLENGTH - 1)
                gsub(/^misra-c2012-/, "", tmp)
                gsub(/[[:space:]]*\|[[:space:]]*$/, "", tmp)
                rule_num = tmp
                expl = substr(line, RSTART + RLENGTH)
                gsub(/^[[:space:]]+/, "", expl)
                explanations[rule_num] = expl
            }
        }
        close(rules_file)
        violation_count = 0
    }
    {
        # Clean up the cppcheck message about --rule-texts
        gsub(/\(use --rule-texts=<file> to get proper output\) /, "", $0)

        # Check if this line contains a MISRA rule violation
        if (match($0, /\[misra-c2012-[0-9.]+\]/)) {
            violation_count++
            print "Violation #" violation_count ":"
            print gensub(/^\[([^:]+):([0-9]+)\]/, "[\\1:\\2](../../\\1#L\\2)", "1", $0)

            rule_match = substr($0, RSTART, RLENGTH)
            gsub(/^\[misra-c2012-/, "", rule_match)
            gsub(/\]$/, "", rule_match)
            rule = rule_match

            explanation = explanations[rule]
            if (explanation == "") explanation = "Rule explanation not available"
            print "    -> Rule " rule ": " explanation

            if (match($0, /^\[([^:]+):([0-9]+)\]/)) {
                loc = substr($0, RSTART + 1, RLENGTH - 2)
                n = split(loc, parts, ":")
                src_file = parts[1]
                src_line = int(parts[2])
                while ((getline src < src_file) > 0) {
                    if (++line_num == src_line) {
                        gsub(/^[[:space:]]+/, "", src)
                        print "    -> Code:\n```c\n" src "\n```"
                        break
                    }
                }
                close(src_file)
                line_num = 0
            }
        } else {
            print $0
        }
    }' "$ACTIVE_VIOLATIONS_FILE"
} > $REPORT_VIOLATION_FILE

# delete the temporary files created during the process
rm $ACTIVE_VIOLATIONS_FILE
rm $ALL_VIOLATIONS_FILE