# Git Exercises

## Part 1: Setup & Config

```bash
git --version
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

## Part 2: Create First Repo

```bash
mkdir my-first-repo
cd my-first-repo
git init
touch readme.txt
```

## Part 3: First Commit

```bash
git status
git add readme.txt
git commit -m "Add readme file"
git log
```

- `git status` shows `readme.txt` as untracked before staging
- After running `git add`, it shows as a new file ready to be committed
- `git log` displays the commit with its hash, author, date, and message

## Part 4: Make Changes

Edit readme.txt and add some text to it. Then check the status:

- `git status` now shows `readme.txt` as modified (not staged)

```bash
git add readme.txt
git commit -m "Update readme with project description"
```

There are now 2 commits in the history.

## Part 5: Exploration

- `git diff` shows line-by-line changes between the working directory and the staging area (i.e. unstaged changes only). Lines in red were removed, lines in green were added.
- `git log --oneline` gives a compact view of the commit history — one line per commit with an abbreviated hash and the commit message.

## Part 6: Branches

```bash
git branch                    # list all branches
git branch feature-script     # create a new branch
git checkout feature-script   # switch to it
git checkout -b dev           # create + switch in one command
git checkout feature-script   # switch back
git branch                    # verify current branch (marked with *)
```

## Part 7: Bash Script on Branch

While on the `feature-script` branch:

1. Create `install.sh` with a shebang line, echo messages, `apt-get update`, and `apt-get install curl`
2. Make it executable:

```bash
chmod +x install.sh
git add install.sh
git commit -m "Add install script"
git log
```

`git log` shows the commits on this branch including the new one.

## Part 8: Merge

```bash
git checkout main
ls                  # install.sh is NOT here
git merge feature-script
ls                  # NOW install.sh appears
git log --oneline   # shows all commits including merged ones
git branch -d feature-script  # clean up the merged branch
```

`install.sh` wasn't visible on `main` because branches are isolated — changes only exist on the branch they were committed to until you merge them in.

## Part 9: Push to GitHub

Create a new repo on GitHub (without a README to avoid merge conflicts), then:

```bash
git remote add origin https://github.com/username/my-first-repo.git
git push -u origin main
```

## Part 10: Delete and Clone

```bash
cd ..
rm -rf my-first-repo
git clone https://github.com/username/my-first-repo.git
cd my-first-repo
ls    # all files are back
```

## Part 11: Full Workflow Practice

Redo the entire workflow from scratch with a repo called `bash-installer`:

```bash
# setup
mkdir bash-installer
cd bash-installer
git init

# add README on main
echo "# Bash Installer" > README.md
git add README.md
git commit -m "Add README"

# create feature branch and add a script
git checkout -b feature-install
cat > setup.sh << 'EOF'
#!/bin/bash
echo "Running setup..."
sudo apt-get update -y
sudo apt-get install -y git curl wget
echo "Done!"
EOF
chmod +x setup.sh
git add setup.sh
git commit -m "Add setup script"

# merge back to main
git checkout main
git merge feature-install
git branch -d feature-install

# push to GitHub (create repo on GitHub first, no README)
git remote add origin https://github.com/username/bash-installer.git
git push -u origin main
```

## Reflection Questions

**1. Why is version control important?**

It tracks changes over time so you can go back to any previous state. It also lets multiple people work on the same project without overwriting each other's work, and gives you a safety net if something breaks.

**2. What is the difference between staging and committing?**

Staging (`git add`) selects which changes you want to include in the next commit. Committing (`git commit`) actually saves those staged changes permanently into the history. The staging area lets you choose to commit only some of your changes — you don't have to commit everything at once.

**3. When should you make a commit?**

After completing a logical unit of work — a feature, a bug fix, or some other meaningful change. Commits should be small and focused so the history is easy to read and you can revert specific things if needed.

**4. What is the difference between `git init` and `git clone`?**

`git init` creates a brand new empty repository locally from scratch. `git clone` copies an existing remote repository to your machine, including its full commit history and all branches.

**5. What makes a good commit message?**

It should be short, descriptive, and written in present tense (like "Add feature" not "Added feature"). A good message explains what the change does and why, not how the code works.

**6. What is the purpose of branches?**

Branches let you isolate your work so you can develop features or fix bugs without affecting the main codebase. This way `main` stays stable while you experiment or build things out.

**7. When should you create a new branch?**

When starting a new feature, fixing a bug, or experimenting with something. Basically any time you don't want to risk breaking main or when you want to keep a set of changes separate until they're ready.
