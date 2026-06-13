set positional-arguments := true

justfile_dir := justfile_directory()
invocation_dir := invocation_directory()
install_locations := env_var_or_default("INSTALL_LOCATIONS", ".claude/skills .codex/skills .roo/skills")

[private]
default: (_usage) (_list)

[private]
_usage:
    @printf '%s\n' \
      'Manage skills from the current folder' \
      '' \
      'Commands:' \
      '  just list' \
      '      Show available skills.' \
      '' \
      '  just install' \
      '      Prompt for a project directory and install all skills there.' \
      '' \
      '  just install <project-dir>' \
      '      Install all skills into the given project directory.' \
      '' \
      '  just install <project-dir> <skill>' \
      '      Install one skill into the given project directory.' \
      '' \
      '  just install -g' \
      '  just install --global' \
      '      Install all skills globally for the current user.' \
      '' \
      '  just install <skill> -g' \
      '  just install -g <skill>' \
      '  just install <skill> --global' \
      '  just install --global <skill>' \
      '      Install one skill globally for the current user.' \
      '' \
      '  just uninstall' \
      '      Prompt for a project directory and remove all skill symlinks from it.' \
      '' \
      '  just uninstall <project-dir>' \
      '      Remove all skill symlinks from the given project directory.' \
      '' \
      '  just uninstall <project-dir> <skill>' \
      '      Remove one skill symlink from the given project directory.' \
      '' \
      '  just uninstall -g' \
      '  just uninstall --global' \
      '      Remove all skill symlinks globally for the current user.' \
      '' \
      '  just uninstall <skill> -g' \
      '  just uninstall -g <skill>' \
      '  just uninstall <skill> --global' \
      '  just uninstall --global <skill>' \
      '      Remove one skill symlink globally for the current user.' \
      '' \
      'Variables:' \
      '  SKILLS_DIR=/path/to/skills just install' \
      '  SKILLS_DIR=/path/to/skills just uninstall' \
      '  SKILLS_DIR=/path/to/skills just list' \
      '      Use another source directory for skills.' \
      '' \
      '  INSTALL_LOCATIONS=".claude/skills .codex/skills .roo/skills" just install' \
      '      Use another list of installation directories.' \
      '' \
      'Options:' \
      '  -g, --global = global for the current user' \
      ''

# Show available skills
list: (_list)

[private]
_list:
    #!/usr/bin/env bash
    set -euo pipefail

    justfile_dir='{{ justfile_dir }}'
    invocation_dir='{{ invocation_dir }}'

    has_skills() {
      local dir="$1"
      local candidate

      [[ -d "$dir" ]] || return 1

      for candidate in "$dir"/*; do
        [[ -d "$candidate" && -f "$candidate/SKILL.md" ]] && return 0
      done

      return 1
    }

    skills_dir="${SKILLS_DIR:-}"

    if [[ -n "$skills_dir" ]]; then
      if [[ "$skills_dir" == "~" ]]; then
        skills_dir="$HOME"
      elif [[ "$skills_dir" == "~/"* ]]; then
        skills_dir="$HOME/${skills_dir#~/}"
      fi

      if [[ "$skills_dir" != /* ]]; then
        skills_dir="$invocation_dir/$skills_dir"
      fi
    elif has_skills "$justfile_dir"; then
      skills_dir="$justfile_dir"
    elif has_skills "$invocation_dir"; then
      skills_dir="$invocation_dir"
    else
      echo "Could not find a skills directory. Run from the skills folder or set SKILLS_DIR=/path/to/skills." >&2
      exit 1
    fi

    if ! has_skills "$skills_dir"; then
      echo "Directory does not contain skills with SKILL.md: $skills_dir" >&2
      exit 1
    fi

    echo "Available skills:"
    for candidate in "$skills_dir"/*; do
      [[ -d "$candidate" && -f "$candidate/SKILL.md" ]] || continue
      basename "$candidate"
    done | sort | sed 's/^/  - /'

# Install skills into a project or globally with -g/--global
install project="" skill="" option="": (_install project skill option)

# Remove symlinks from a project or globally with -g/--global
uninstall project="" skill="" option="": (_uninstall project skill option)

[private]
_install project="" skill="" option="":
    #!/usr/bin/env bash
    set -euo pipefail

    justfile_dir='{{ justfile_dir }}'
    invocation_dir='{{ invocation_dir }}'
    install_locations='{{ install_locations }}'
    project="${1:-}"
    skill="${2:-}"
    option="${3:-}"
    target="project"

    normalize_args() {
      case "$project" in
        "-g"|"--global"|"global")
          target="global"
          project=""
          ;;
      esac

      case "$skill" in
        "-g"|"--global"|"global")
          target="global"
          skill="$project"
          project=""
          ;;
      esac

      case "$option" in
        "")
          ;;
        *)
          echo "Unknown extra argument: $option" >&2
          echo "Available options: -g, --global" >&2
          exit 1
          ;;
      esac
    }

    has_skills() {
      local dir="$1"
      local candidate

      [[ -d "$dir" ]] || return 1

      for candidate in "$dir"/*; do
        [[ -d "$candidate" && -f "$candidate/SKILL.md" ]] && return 0
      done

      return 1
    }

    resolve_skills_dir() {
      local dir="${SKILLS_DIR:-}"

      if [[ -n "$dir" ]]; then
        if [[ "$dir" == "~" ]]; then
          dir="$HOME"
        elif [[ "$dir" == "~/"* ]]; then
          dir="$HOME/${dir#~/}"
        fi
      elif has_skills "$justfile_dir"; then
        dir="$justfile_dir"
      elif has_skills "$invocation_dir"; then
        dir="$invocation_dir"
      else
        echo "Could not find a skills directory. Run from the skills folder or set SKILLS_DIR=/path/to/skills." >&2
        exit 1
      fi

      if [[ "$dir" != /* ]]; then
        dir="$invocation_dir/$dir"
      fi

      if ! has_skills "$dir"; then
        echo "Directory does not contain skills with SKILL.md: $dir" >&2
        exit 1
      fi

      (cd "$dir" && pwd -P)
    }

    available_skills() {
      local candidate

      for candidate in "$skills_dir"/*; do
        [[ -d "$candidate" && -f "$candidate/SKILL.md" ]] || continue
        basename "$candidate"
      done | sort
    }

    print_available_skills() {
      echo "Available skills:" >&2
      available_skills | sed 's/^/  - /' >&2
    }

    expand_path() {
      local path="$1"

      if [[ "$path" == "~" ]]; then
        path="$HOME"
      elif [[ "$path" == "~/"* ]]; then
        path="$HOME/${path#~/}"
      fi

      if [[ "$path" != /* ]]; then
        path="$invocation_dir/$path"
      fi

      printf '%s\n' "$path"
    }

    prompt_project_dir() {
      local answer

      if [[ ! -t 0 ]]; then
        echo "Project directory is required: just install <project-dir> [skill]" >&2
        exit 1
      fi

      printf "Project directory [%s]: " "$invocation_dir" >&2
      read -r answer
      printf '%s\n' "${answer:-$invocation_dir}"
    }

    prepare_project_dir() {
      local selected_project="$1"

      if [[ -z "$selected_project" ]]; then
        selected_project="$(prompt_project_dir)"
      fi

      selected_project="$(expand_path "$selected_project")"

      if [[ ! -d "$selected_project" ]]; then
        echo "Project directory not found: $selected_project" >&2
        exit 1
      fi

      (cd "$selected_project" && pwd -P)
    }

    prepare_root() {
      local root="$1"
      local link_target

      if [[ -L "$root" ]]; then
        link_target="$(readlink "$root" || true)"
        rm "$root"
        mkdir -p "$root"
        echo "  i replaced symlink $root -> $link_target with a directory"
      elif [[ -e "$root" && ! -d "$root" ]]; then
        echo "Cannot create skills directory, path is already occupied by a file: $root" >&2
        exit 1
      else
        mkdir -p "$root"
      fi
    }

    build_roots() {
      local base="$1"
      local relative

      roots=()
      for relative in $install_locations; do
        roots+=("$base/$relative")
      done
    }

    link_skill() {
      local root="$1"
      local name="$2"
      local source="$skills_dir/$name"
      local destination="$root/$name"

      if [[ -e "$destination" && ! -L "$destination" ]]; then
        echo "  ! skipping $destination: path exists and is not a symlink" >&2
        return 1
      fi

      ln -sfn "$source" "$destination"
      echo "  ✓ $destination -> $source"
    }

    normalize_args
    skills_dir="$(resolve_skills_dir)"

    selected_skills=()
    if [[ -n "$skill" ]]; then
      if [[ "$skill" == */* || "$skill" == "." || "$skill" == ".." ]]; then
        echo "Invalid skill name: $skill" >&2
        print_available_skills
        exit 1
      fi

      if [[ ! -f "$skills_dir/$skill/SKILL.md" ]]; then
        echo "Skill not found: $skill" >&2
        print_available_skills
        exit 1
      fi

      selected_skills+=("$skill")
    else
      while IFS= read -r name; do
        selected_skills+=("$name")
      done < <(available_skills)
    fi

    if [[ "${#selected_skills[@]}" -eq 0 ]]; then
      echo "No skills found in $skills_dir" >&2
      exit 1
    fi

    roots=()
    scope="into project"

    case "$target" in
      "global")
        build_roots "$HOME"
        scope="globally for the current user"
        ;;
      "project")
        project_dir="$(prepare_project_dir "$project")"
        build_roots "$project_dir"
        scope="into project $project_dir"
        ;;
    esac

    echo "Installing skills from $skills_dir $scope..."

    for root in "${roots[@]}"; do
      prepare_root "$root"
    done

    failed=0
    for name in "${selected_skills[@]}"; do
      for root in "${roots[@]}"; do
        link_skill "$root" "$name" || failed=1
      done
    done

    if [[ "$failed" -ne 0 ]]; then
      echo "Done with warnings: some paths were not overwritten." >&2
      exit 1
    fi

    echo "Done!"

[private]
_uninstall project="" skill="" option="":
    #!/usr/bin/env bash
    set -euo pipefail

    justfile_dir='{{ justfile_dir }}'
    invocation_dir='{{ invocation_dir }}'
    install_locations='{{ install_locations }}'
    project="${1:-}"
    skill="${2:-}"
    option="${3:-}"
    target="project"

    normalize_args() {
      case "$project" in
        "-g"|"--global"|"global")
          target="global"
          project=""
          ;;
      esac

      case "$skill" in
        "-g"|"--global"|"global")
          target="global"
          skill="$project"
          project=""
          ;;
      esac

      case "$option" in
        "")
          ;;
        *)
          echo "Unknown extra argument: $option" >&2
          echo "Available options: -g, --global" >&2
          exit 1
          ;;
      esac
    }

    has_skills() {
      local dir="$1"
      local candidate

      [[ -d "$dir" ]] || return 1

      for candidate in "$dir"/*; do
        [[ -d "$candidate" && -f "$candidate/SKILL.md" ]] && return 0
      done

      return 1
    }

    resolve_skills_dir() {
      local dir="${SKILLS_DIR:-}"

      if [[ -n "$dir" ]]; then
        if [[ "$dir" == "~" ]]; then
          dir="$HOME"
        elif [[ "$dir" == "~/"* ]]; then
          dir="$HOME/${dir#~/}"
        fi
      elif has_skills "$justfile_dir"; then
        dir="$justfile_dir"
      elif has_skills "$invocation_dir"; then
        dir="$invocation_dir"
      else
        echo "Could not find a skills directory. Run from the skills folder or set SKILLS_DIR=/path/to/skills." >&2
        exit 1
      fi

      if [[ "$dir" != /* ]]; then
        dir="$invocation_dir/$dir"
      fi

      if ! has_skills "$dir"; then
        echo "Directory does not contain skills with SKILL.md: $dir" >&2
        exit 1
      fi

      (cd "$dir" && pwd -P)
    }

    available_skills() {
      local candidate

      for candidate in "$skills_dir"/*; do
        [[ -d "$candidate" && -f "$candidate/SKILL.md" ]] || continue
        basename "$candidate"
      done | sort
    }

    expand_path() {
      local path="$1"

      if [[ "$path" == "~" ]]; then
        path="$HOME"
      elif [[ "$path" == "~/"* ]]; then
        path="$HOME/${path#~/}"
      fi

      if [[ "$path" != /* ]]; then
        path="$invocation_dir/$path"
      fi

      printf '%s\n' "$path"
    }

    prompt_project_dir() {
      local answer

      if [[ ! -t 0 ]]; then
        echo "Project directory is required: just uninstall <project-dir> [skill]" >&2
        exit 1
      fi

      printf "Project directory [%s]: " "$invocation_dir" >&2
      read -r answer
      printf '%s\n' "${answer:-$invocation_dir}"
    }

    prepare_project_dir() {
      local selected_project="$1"

      if [[ -z "$selected_project" ]]; then
        selected_project="$(prompt_project_dir)"
      fi

      selected_project="$(expand_path "$selected_project")"

      if [[ ! -d "$selected_project" ]]; then
        echo "Project directory not found: $selected_project" >&2
        exit 1
      fi

      (cd "$selected_project" && pwd -P)
    }

    remove_skill() {
      local root="$1"
      local name="$2"
      local destination="$root/$name"
      local link_target

      if [[ -L "$destination" ]]; then
        link_target="$(readlink "$destination" || true)"
        rm "$destination"
        echo "  ✓ removed $destination -> $link_target"
      elif [[ -e "$destination" ]]; then
        echo "  ! skipping $destination: path exists and is not a symlink" >&2
        return 1
      else
        echo "  - $destination not found"
      fi
    }

    build_roots() {
      local base="$1"
      local relative

      roots=()
      for relative in $install_locations; do
        roots+=("$base/$relative")
      done
    }

    normalize_args

    selected_skills=()
    if [[ -n "$skill" ]]; then
      if [[ "$skill" == */* || "$skill" == "." || "$skill" == ".." ]]; then
        echo "Invalid skill name: $skill" >&2
        exit 1
      fi

      selected_skills+=("$skill")
    else
      skills_dir="$(resolve_skills_dir)"

      while IFS= read -r name; do
        selected_skills+=("$name")
      done < <(available_skills)
    fi

    if [[ "${#selected_skills[@]}" -eq 0 ]]; then
      echo "No skills found." >&2
      exit 1
    fi

    roots=()
    scope="from project"

    case "$target" in
      "global")
        build_roots "$HOME"
        scope="globally for the current user"
        ;;
      "project")
        project_dir="$(prepare_project_dir "$project")"
        build_roots "$project_dir"
        scope="from project $project_dir"
        ;;
    esac

    echo "Removing skill symlinks $scope..."

    failed=0
    for root in "${roots[@]}"; do
      if [[ -L "$root" ]]; then
        if [[ -z "$skill" ]]; then
          link_target="$(readlink "$root" || true)"
          rm "$root"
          echo "  ✓ removed old symlink $root -> $link_target"
        else
          echo "  ! skipping $root: it is a symlink to the whole skills directory, cannot remove one skill from it" >&2
          failed=1
        fi

        continue
      fi

      if [[ ! -d "$root" ]]; then
        echo "  - $root not found"
        continue
      fi

      for name in "${selected_skills[@]}"; do
        remove_skill "$root" "$name" || failed=1
      done
    done

    if [[ "$failed" -ne 0 ]]; then
      echo "Done with warnings: some paths were not removed." >&2
      exit 1
    fi

    echo "Done!"
