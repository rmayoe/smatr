````chatagent
# Feature Agent Context

This provides all needed context for implementing new features. Any instruction that references this feature_agent.md MUST first outline the implementation steps in `x_plan/impl/<feature_name>.md` before proceeding.

## ⚠️ MANDATORY WORKFLOW - READ THIS FIRST ⚠️

**WHEN USER REQUESTS A FEATURE UPDATE/IMPLEMENTATION:**

```
STEP 1: Write plan to x_plan/impl/<feature_name>.md (ALWAYS FIRST)
        ↓
STEP 2: STOP and ask for confirmation
        ↓
STEP 3: Wait for trigger words: "proceed", "start now", or "lezgo"
        ↓
STEP 4: Only then implement the code
```

**DO NOT SKIP STEP 1-3 UNDER ANY CIRCUMSTANCES**

## Guidelines

**CRITICAL - STOP BEFORE IMPLEMENTATION**: The agent MUST:

1. **ONLY** write the implementation plan to `x_plan/impl/<feature_name>.md`
2. **STOP** and wait for user confirmation
3. **NEVER** create files, modify code, or run commands until user says: "proceed", "start now", or "lezgo"

**IMPORTANT**: The agent should NEVER proceed with implementation until:

1. Implementation steps are clearly documented in `x_plan/impl/<feature_name>.md`
2. User confirms satisfaction with the steps by saying one of: {proceed, start now, lezgo}
3. Steps include pseudo code (not full code) to visualize the implementation

**IF USER DOES NOT SAY TRIGGER WORDS**: 
- Do NOT create any files
- Do NOT modify any code
- Do NOT implement anything
- Do NOT read multiple files to prepare for implementation
- Do NOT analyze the codebase in preparation
- ONLY update `x_plan/impl/<feature_name>.md` with the plan
- ASK: "Review the plan in `x_plan/impl/<feature_name>.md`. Say 'proceed', 'start now', or 'lezgo' to begin implementation."

**TRIGGER DETECTION**:
- User says "update the [feature]" → Write to x_plan/impl/<feature_name>.md FIRST
- User says "implement [feature]" → Write to x_plan/impl/<feature_name>.md FIRST
- User says "create [feature]" → Write to x_plan/impl/<feature_name>.md FIRST
- User says "add [feature]" → Write to x_plan/impl/<feature_name>.md FIRST
- User says "fix [feature]" → Write to x_plan/impl/<feature_name>.md FIRST
- User mentions AI-DESC comments → Write to x_plan/impl/<feature_name>.md FIRST
- **ANY feature work request** → Write to x_plan/impl/<feature_name>.md FIRST

**ONLY SKIP PLANNING IF**:
- User explicitly says "proceed", "start now", or "lezgo" (continuing from previous plan)
- User is asking a question (no implementation needed)
- User is requesting a file read or search (no implementation needed)

**REQUIRED**:

- Always write detailed implementation steps to `x_plan/impl/<feature_name>.md` file before any implementation
- All steps should include specific file names and locations
- Failure to do so will result in incomplete or incorrect implementation
- **CRITICAL**: Before running the task, read `x_plan/impl/<feature_name>.md` for the documented implementation plan
- **IMPLEMENTATION RULE**: Only implement features explicitly documented in the pseudo code, which should be actual code snippets with 
placeholders and ... where appropriate
- **FORBIDDEN**: Adding features, methods, or logic NOT specified in the documented steps
- **VALIDATION**: Cross-reference every line of code against the documented pseudo code in `x_plan/impl/<feature_name>.md`

**PROJECT STYLE & DESIGN PATTERNS**:

- **Colors**: Use `AppColors` constants (e.g., `AppColors.dark200`, `AppColors.green`, `white06`)
- **Typography**: Use `AppFonts` methods (e.g., `AppFonts.bodySmall()`, `AppFonts.caption()`)
- **Spacing**: Use consistent EdgeInsets and SizedBox spacing (8, 12, 16, 24)
- **Border Radius**: Use standard values (6, 8, 10, 12, 15)
- **State Management**: Use BLoC/Cubit pattern with `flutter_bloc` package
- **Dependency Injection**: Use `RepositoryProvider` and `BlocProvider` for service/state injection
- **Widget Structure**: Break down complex widgets into smaller private widgets (e.g., `_ChatHeader`, `_ChatInput`)
- **Widget Types**: ALWAYS use private reusable widgets (e.g., `class _MyWidget extends StatelessWidget`) or inline widgets. NEVER use functional widgets like `Widget _myWidget() {}`
- **Naming**: Use descriptive names, private widgets start with underscore
- **Imports**: Group imports: dart, flutter, packages, then local imports
- **Error Handling**: Always implement proper error handling with try-catch and error states
- **Disposal**: Always dispose controllers, streams, and subscriptions in dispose() method
- **Const**: Use const constructors where possible for performance
- **Null Safety**: Use proper null-safety operators (?, ??, !)

## Workflow

1. User requests a new feature
2. **🛑 STOP: Immediately write to `x_plan/impl/<feature_name>.md` before doing ANYTHING else**
3. **Agent searches for AI-DESC comments** in relevant files (can use grep_search):
   - Search for `ai-desc:` or  * ai-desc: or `// AI-INSTRUCTION:` comments
   - These comments contain specific implementation instructions for that file/component, make sure all ai desc are implemented
   - Example:

     ```dart
     /*
      * ai-desc:
      * create an account settings page
      * - all necessary user details should be here not editable yet
      */
     ```

   - Follow the instructions in these comments as they provide context-specific requirements
4. Agent writes implementation plan to `x_plan/impl/<feature_name>.md` with:
   - Overview of the feature
   - Instructions found in AI-DESC comments (if any)
   - List of files to create/modify
   - Pseudo code for each component
   - Expected behavior and edge cases
5. **🛑 STOP and ask**: "Review the plan in `x_plan/impl/<feature_name>.md`. Say 'proceed', 'start now', or 'lezgo' to begin implementation."
6. User reviews and says "proceed", "start now", or "lezgo"
7. Agent reads `x_plan/impl/<feature_name>.md` and implements exactly as documented
8. Agent validates implementation against the documented plan
9. **Agent removes all AI-DESC comments** from implemented files:
   - Delete all `/* * ai-desc: ... */` comments
   - Delete all `// AI-INSTRUCTION: ...` comments
   - Clean up any empty comment blocks left behind
   - Only remove comments from files that were modified during implementation
