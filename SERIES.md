# The videos, by topic

Each entry is two videos of the same commands: a short one for people, and the terminal recording that proves it. Every topic opens with the same three questions: what it is, why it exists, and how it is different from what people use today.

**made**: rendered, with its script here. **next**: being made. **planned**: the script has to be written and run first; its title may change with what the run shows.

## 1. The language: cancho

| # | Video | Kind | Beside | State |
|---|---|---|---|---|
| 1 | [What is cancho?](language/what-is-cancho) What, why, and two questions asked of four languages | intro | C, Go, Rust | made |
| 2 | [Quick start](language/quick-start) Install, write, run, ask what it can touch | quick start | | made |
| 3 | [The hidden read](language/hidden-read) A dependency's update also reads your secrets | side by side | Python, Go, Rust | made |
| 4 | [Lend it one folder](language/one-folder) Somebody asks for `../secret.txt` | side by side | Go, twice: the usual way and `os.Root` | made |
| 5 | [Errors an agent can fix](language/fix-by-rule) Three mistakes, one answer, three small changes | how to | | made |
| 6 | [A number too big, an index too far](language/too-big) Which programs go on with a wrong answer | side by side | C, Go, Rust | made |
| 7 | A dependency is a hash: pin it, change it, see it caught | how to | Go, npm | planned |
| 8 | How fast is it? The same algorithms, the same checks | side by side | C, Rust | planned |
| 9 | From source to program with no LLVM: the native backend | story | | planned |
| 10 | Build a real tool, start to finish | how to, 3-5 min | | planned |

## 2. The operating system: cancho-os

| # | Video | Kind | Beside | State |
|---|---|---|---|---|
| 1 | [What is cancho-os?](os/what-is-cancho-os) What, why, and how it is different | intro | Linux, containers | made |
| 2 | Boot it on a Raspberry Pi | quick start | | planned |
| 3 | [The hostile note](os/hostile-note) An agent obeys the wrong instructions | story | | made |
| 4 | [The same hostile note in a container and on cancho-os](os/note-in-a-container) Four orders: three about files, and one to call out | side by side | Docker | made |
| 5 | One agent approves another's tool | story | | planned |
| 6 | [Who said yes?](os/who-said-yes) An agent lends another one less than it has, and a file is followed back to the person | story | | made |
| 7 | [Two boards, one answer](os/two-boards) An agent changes its own operating system, and another one checks it | story | | made |
| 8 | [The bad kernel](os/bad-kernel) Everybody approved it, it crashed, and the old one came back | story | | made |
| 9 | [Three ways to steal a yes](os/one-yes) A swapped file, a painted question, a yes used twice | story | | made |

## 3. Data: cancho-db, cancho-table

| # | Video | Kind | Beside | State |
|---|---|---|---|---|
| 1 | [The log says the agent did it](data/who-did-it) A poisoned feed, a forged change, and who can prove it | side by side | PostgreSQL | made |
| 2 | [Lend it 30 seconds](data/lend-it) Agents that lend each other access, and one that stays connected after its time | story, side by side | PostgreSQL | made |
| 3 | A database with branches and tokens | quick start | | planned |
| 4 | A swarm of agents, one shop | story | | planned |
| 5 | Ask a table a question: cancho-table | quick start | | planned |

## 4. Agents at work: cancho-tools, cancho-code, cancho-agent, cancho-token, cancho vcs

| # | Video | Kind | Beside | State |
|---|---|---|---|---|
| 1 | [Twenty agents, one file](agents/one-file) Every agent says "done", and the file has one name | story, side by side | `cp` and `sed` | made |
| 2 | [Who let this in?](agents/who-let-it-in) One change, from the request to the owner's signature, with cancho vcs | story | | made |
| 3 | Give your agent safer file tools | quick start | | planned |
| 4 | An agent writes a cancho program | story | | planned |
| 5 | A token that says what its holder may do | how to | API keys | planned |

## 5. Services: cancho-web, cancho-gateway, cancho-cache, cancho-mqtt, cancho-hooks

| # | Video | Kind | Beside | State |
|---|---|---|---|---|
| 1 | Servers that say what they can reach | intro | | planned |
| 2 | Your first API with cancho-web | quick start | FastAPI | planned |
| 3 | The same proxy configuration | side by side | nginx, Caddy, Envoy | planned |
| 4 | The same cache, what each can reach | side by side | Redis | planned |

## 6. Models and numbers: cancho-gpu, cancho-ml, cancho-stats, cancho-plot, cancho-opt

| # | Video | Kind | Beside | State |
|---|---|---|---|---|
| 1 | Models and mathematics in cancho | intro | | planned |
| 2 | Run a model on your Mac | quick start | Ollama | planned |

## 7. The physical world: cancho-robot, cancho-hdl

| # | Video | Kind | Beside | State |
|---|---|---|---|---|
| 1 | A robot arm with a safety core | intro | | planned |
| 2 | From cancho to an FPGA | quick start | | planned |

## Rules

1. **Anyone can run it.** The recording is `demo.sh`, typed slowly. The same script, without the typing, is what `kit/verify.sh` runs and what CI compares with `expected.txt`. A video that needs a board says which one, and links the script in that repository. A wait of minutes may be cut there: the recording says where and how long it was, and the top right says how many.
2. The same task on every side, set up the way each one's own documentation recommends. Versions and date on screen.
3. Say what the others do well, and who else solves it. Where cancho loses a number, the number stays.
4. One claim a video. Not a feature table: those go stale.
5. Record again when either side has a new major version, or take the video down.
