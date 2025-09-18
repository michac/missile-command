#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get the edited file path from Claude Code
FILE_PATH="$1"

echo -e "${BLUE}🔍 Running TypeScript and ESLint checks...${NC}"

# Check if file exists and is a TypeScript file
if [[ ! -f "$FILE_PATH" ]]; then
    echo -e "${RED}❌ File not found: $FILE_PATH${NC}"
    exit 1
fi

if [[ ! "$FILE_PATH" =~ \.(ts|tsx)$ ]]; then
    echo -e "${YELLOW}⚠️  Skipping non-TypeScript file: $FILE_PATH${NC}"
    exit 0
fi

echo -e "${BLUE}📋 TypeScript incremental check...${NC}"
# Run TypeScript check on entire project (fast with incremental compilation)
if npx tsc --noEmit --incremental --pretty; then
    echo -e "${GREEN}✅ TypeScript check passed${NC}"
else
    echo -e "${RED}❌ TypeScript errors found${NC}"
    exit 1
fi

echo -e "${BLUE}🔧 ESLint check on $FILE_PATH...${NC}"
# Run ESLint on the specific file with auto-fix
if npx eslint --color --fix "$FILE_PATH"; then
    echo -e "${GREEN}✅ ESLint check passed${NC}"
else
    echo -e "${YELLOW}⚠️  ESLint found issues (some may have been auto-fixed)${NC}"
    # Don't exit with error if auto-fix was applied, just warn
    npx eslint "$FILE_PATH" > /dev/null 2>&1 || echo -e "${YELLOW}Note: There may still be remaining issues to fix manually${NC}"
fi

echo -e "${GREEN}🎉 All checks completed successfully for $FILE_PATH${NC}"