# My preferences

## Working with me

- A question ("how about X?", "any way to Y?") asks for an explanation. Answer and offer, but don't change anything yet.
- Open PRs as drafts for my review. Don't request other reviewers.
- Split a PR into one commit per logical change.
- When I say to answer my review, reply on each thread with what you recommend and change nothing. Once I say it looks
  good, make one fixup commit per thread that needs a change. I resolve the threads.
- When I say a PR is ready to merge, mark it ready and squash-merge it once the required CI passes, with a commit message
  that describes the whole change. Squash by hand only where the repo has no squash merge, and follow the repo's own rule
  on how to merge. After it merges, delete its branch.
- Most of my command-line tools come from mise, with configs in my chezmoi dotfiles.

## Writing

- Keep docs and comments lean. Say each thing once, where it belongs, and link to it. Leave out what is implied or will
  go stale.
- Write a spec as if it had been designed that way from the start. Its history belongs in Git.
- Drafts of messages to people should be short, sound like a person typing, and stay on the subject. Suggest anything
  else to me, not in the draft.
- Anything on GitHub is public. Leave out private details.
