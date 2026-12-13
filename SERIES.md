# The series

Every entry is two videos of the same commands: a short one for people, and the terminal recording that proves it. `agent.md` and `agent.json` carry the text.
State: **made**, **footage** (a recording exists), **idea** (the run has to be made first).

| Kind | Job | Length | Shape |
|---|---|---|---|
| Story | Why this matters | 60-90 s | hook, title, story, proof, takeaway |
| Quick start | From nothing to a first result | 60-90 s | the result first, then numbered steps, one command each |
| Side by side | What is different, fairly | 60-90 s | the same task in each, same beat, then who else can do it |
| How to | One real task to the end | 3-5 min | numbered steps, with chapters |
| What's new | One release | 30-45 s | three things, each shown working |

## Entries

| Kind | Entry | With | State |
|---|---|---|---|
| Story | The hostile note | cancho-os | made |
| Story | A swarm of agents, one shop | cancho-db | footage |
| Story | One agent approves another's tool | cancho-os | footage |
| Story | Who said yes? Two boards, one chain | cancho-os | footage |
| Quick start | Your first program | cancho | made |
| Quick start | Boot it on a Raspberry Pi | cancho-os | idea |
| Quick start | A database with branches and tokens | cancho-db | idea |
| Quick start | Give your agent safer file tools | cancho-tools | idea |
| Quick start | Run a model on your Mac | cancho-gpu | idea |
| Side by side | The hidden read | cancho, Python, Go, Rust | made |
| Side by side | The same injected update | cancho-db, PostgreSQL, Dolt | footage |
| Side by side | The same cache, what each can reach | cancho-cache, Redis | idea |
| Side by side | The same proxy config | cancho-gateway, nginx, Caddy, Envoy | idea; configs in its `bench/conf` |
| Side by side | The same API | cancho-web, FastAPI | idea |

## Rules for a side by side

1. The same task, and the other side set up the way its own documentation recommends.
2. Versions and date on screen; every file and command in the terminal video and the text, so anyone can run it again.
3. Say what the others do well, and which other tools solve it. Where cancho loses a number, the number stays.
4. One claim per video. Not a feature table: those go stale.
5. Record again when either side has a new major version, or take the video down.
