# GitHub Push Skill

Push files from any workspace folder to any GitHub repository.

## Setup

1. Create a `.env` file in your workspace with:
   ```
   GITHUB_TOKEN=ghp_your_token_here
   ```

2. The token needs `repo` scope for private repos or `public_repo` for public only.

## Usage

```
/github-push <source-folder> <repo-url> <commit-message>
```

### Arguments
- `source-folder`: Path relative to workspace (e.g., `my-project` or `folder/subfolder`)
- `repo-url`: Full GitHub repo URL (e.g., `https://github.com/username/repo.git`)
- `commit-message`: Your commit message (use quotes for multi-word)

### Examples

Push a folder to a new repo:
```
/github-push my-project https://github.com/myorpheus/my-project.git "Initial commit"
```

Push updated files:
```
/github-push docs https://github.com/myorpheus/docs.git "Update documentation"
```

## How It Works

1. Clones the destination repo (or initializes if new)
2. Copies files from workspace to repo
3. Commits with your message
4. Pushes to remote

## Security

- Never commit tokens to GitHub
- Token is stored in `.env` (already in `.gitignore`)
- Token needs minimal scope needed
