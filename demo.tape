# FastClaude Demo Recording Script
# Run with: vhs demo.tape

# Configuration
Output demo.gif
Set FontSize 14
Set Width 800
Set Height 500
Set Theme "Dracula"
Set Padding 20

# Start
Type "# FastClaude - Multi-repo quick launcher for Claude Code"
Enter
Sleep 1s

Type "# Let's see it in action!"
Enter
Sleep 1s

# Show help
Type "fcl"
Enter
Sleep 2s

# List projects (empty initially)
Type "fcl --list"
Enter
Sleep 2s

# Add first project
Type "# Add some projects..."
Enter
Sleep 500ms

Type "fcl add frontend ~/work/frontend"
Enter
Sleep 1s

Type "fcl add backend ~/work/backend"
Enter
Sleep 1s

Type "fcl add mobile-app ~/work/mobile"
Enter
Sleep 1s

# Show project list
Type "fcl --list"
Enter
Sleep 2s

# Demo tab completion
Type "# Tab completion works great!"
Enter
Sleep 500ms

Type "fcl fro"
Sleep 500ms
# Simulate tab press (user sees completion)
Type "ntend"
Sleep 1s
Ctrl+C
Sleep 500ms

# Launch a project
Type "# Launch a project"
Enter
Sleep 500ms

Type "fcl frontend"
Enter
Sleep 2s

# Show YOLO mode
Type "# Or use YOLO mode to skip permissions"
Enter
Sleep 500ms

Type "fcl backend --yolo"
Enter
Sleep 2s

# End
Type "# That's it! Fast and simple."
Enter
Sleep 2s
