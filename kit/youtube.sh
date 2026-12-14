#!/bin/sh
# Puts a pair of videos on YouTube. Needs curl, jq, openssl and nc. Nothing is public until `publish`, or the moment given to `schedule`.
#
#   <name> is the folder, for example language/quick-start
#
#   kit/youtube.sh login              once: prints a link to Google's consent page, and waits for its answer on this computer
#   kit/youtube.sh upload <name>      the terminal video, then the human one with the terminal's link in its description; both PRIVATE
#   kit/youtube.sh publish <name>     makes both public, and leaves a comment with the link on the human one
#   kit/youtube.sh schedule <name> 2027-01-05T16:00:00Z   YouTube makes both public at that moment (UTC); again with another time moves it.
#                                     A private video takes no comment: run `publish` any time after it is out, for that
#   kit/youtube.sh thumbnail <name>   the human video's title card as its thumbnail; upload does it too. Needs ffmpeg, and a channel with its phone verified
#   kit/youtube.sh upload <name> --dry-run   prints what would be sent, sends nothing
#
# Before the first login, in Google Cloud (console.cloud.google.com), with the account that owns the channel: a project, the YouTube Data API v3
# enabled, and an OAuth client of type "Desktop app". Save its JSON as $CANCHO_YT/client.json.
#
# Not in the API, so by hand in YouTube Studio: the end-screen video element (README) and pinning the comment.
# Secrets live in $CANCHO_YT (default ~/.config/cancho-videos), mode 600, never in this repository.
set -eu
umask 077
ROOT=$(cd "$(dirname "$0")/.." && pwd)
CONF=${CANCHO_YT:-$HOME/.config/cancho-videos}
API=${YT_API:-https://www.googleapis.com}        # the tests point these at a local server
TOKEN_URL=${YT_TOKEN_URL:-https://oauth2.googleapis.com/token}
SCOPES="https://www.googleapis.com/auth/youtube.force-ssl https://www.googleapis.com/auth/youtube.upload"
die() { echo "youtube.sh: $*" >&2; exit 1; }
enc() { jq -rn --arg s "$1" '$s|@uri'; }
client() { [ -f "$CONF/client.json" ] || die "no $CONF/client.json (see the top of this script)"; jq -er ".installed.$1" "$CONF/client.json"; }

# secrets go to curl on its standard input, not on the command line, where other programs could read them
token_post() { curl -sS --data @- "$TOKEN_URL"; }
access() {
  [ -f "$CONF/token.json" ] || die "not logged in: kit/youtube.sh login"
  printf 'grant_type=refresh_token&client_id=%s&client_secret=%s&refresh_token=%s' \
    "$(enc "$(client client_id)")" "$(enc "$(client client_secret)")" "$(enc "$(jq -er .refresh_token "$CONF/token.json")")" |
    token_post | jq -er .access_token || die "Google did not renew the login: run login again"
}
# call <method> <url> [curl arguments]: the answer on stdout, or the API's own error and a stop
call() {
  m=$1; u=$2; shift 2
  printf 'header = "Authorization: Bearer %s"\n' "$ACCESS" > "$WORK/auth"
  code=$(curl -sS -K "$WORK/auth" -X "$m" -o "$WORK/answer" -w '%{http_code}' "$@" "$u")
  case $code in 2*) cat "$WORK/answer" ;; *) echo "youtube.sh: $m $u answered $code" >&2; cat "$WORK/answer" >&2; return 1 ;; esac
}

login() {
  mkdir -p "$CONF"
  verifier=$(openssl rand -hex 32); state=$(openssl rand -hex 16)
  challenge=$(printf %s "$verifier" | openssl dgst -sha256 -binary | openssl base64 -A | tr '+/' '-_' | tr -d '=')
  back=http://127.0.0.1:8976
  url="https://accounts.google.com/o/oauth2/v2/auth?response_type=code&access_type=offline&prompt=consent&code_challenge_method=S256&code_challenge=$challenge&state=$state&redirect_uri=$(enc $back)&scope=$(enc "$SCOPES")&client_id=$(enc "$(client client_id)")"
  echo "Open this, choose the channel's account, and allow:"; echo; echo "$url"; echo
  # Google sends the browser to this computer with the code. One connection at a time; those that are not this login's (a browser opens spare ones) are passed over
  page='Done. You can close this page and go back to the terminal.'
  while :; do
    got=$(printf 'HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: %s\r\nConnection: close\r\n\r\n%s' ${#page} "$page" | nc -l 127.0.0.1 8976 | sed -n '1s/^GET \([^ ]*\) .*/\1/p') || die "port 8976 is taken"
    case $got in *"state=$state"*) break ;; esac
    sleep 0.2
  done
  code=$(printf %s "$got" | sed -n 's/.*[?&]code=\([^&]*\).*/\1/p'); [ -n "$code" ] || die "Google answered: $(printf %s "$got" | sed -n 's/.*[?&]error=\([^&]*\).*/\1/p')"
  printf 'grant_type=authorization_code&client_id=%s&client_secret=%s&code=%s&code_verifier=%s&redirect_uri=%s' \
    "$(enc "$(client client_id)")" "$(enc "$(client client_secret)")" "$code" "$verifier" "$(enc $back)" | token_post > "$CONF/token.json"
  jq -e .refresh_token "$CONF/token.json" > /dev/null || die "Google gave no login back: $(jq -r '.error_description // .error' "$CONF/token.json")"
  echo "logged in"
}

# meta <human|terminal> <terminal link>: what YouTube is told about a video, out of <name>/video.json
meta() {
  jq --arg k "$1" --arg link "$2" --arg where "$NAME" '{snippet: {title: .[$k].title, description: ((if $link != "" then "The real commands: " + $link + "\n\n" else "" end) + .[$k].description + "\n\nRun it yourself, code and complete output: https://github.com/alpibrusl/cancho-videos/tree/main/" + $where + "\ncancho: https://cancho.dev\nSource: https://github.com/alpibrusl/" + .name),
      tags: .tags, categoryId: "28", defaultLanguage: "en"},
    status: {privacyStatus: "private", selfDeclaredMadeForKids: false, containsSyntheticMedia: false, license: "youtube", embeddable: true}}' "$D/video.json"
}
# send <human|terminal> <file> <terminal link>: prints the new video's id
send() {
  meta "$1" "$3" > "$WORK/meta.json"
  call POST "$API/upload/youtube/v3/videos?uploadType=resumable&part=snippet,status" -D "$WORK/head" -H 'Content-Type: application/json; charset=UTF-8' \
    -H 'X-Upload-Content-Type: video/mp4' --data-binary "@$WORK/meta.json" > /dev/null
  to=$(tr -d '\r' < "$WORK/head" | sed -n 's/^[Ll]ocation: //p'); [ -n "$to" ] || die "no upload address"
  call PUT "$to" -H 'Content-Type: video/mp4' --data-binary "@$2" | jq -er .id
}
save() { jq "$@" "$D/uploaded.json" > "$WORK/up" && cat "$WORK/up" > "$D/uploaded.json"; }

cmd=${1:-}; [ "$cmd" = login ] && { login; exit; }
NAME=${2:-}; D=$ROOT/$NAME; H=$ROOT/out/$NAME.mp4; T=$ROOT/out/$NAME-terminal.mp4
case $cmd in upload|publish|schedule|thumbnail) ;; *) sed -n '2,13p' "$0"; exit 2 ;; esac
[ -n "$NAME" ] && [ -f "$D/video.json" ] || die "no $NAME/video.json"
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT

# thumb <human video's id>: without one YouTube picks a frame by itself, so a refusal is said and does not stop an upload
thumb() {
  # the card is up from t0 to t1, the last two numbers of the page's card(); second 9 for a page that draws its own
  at=$(sed -n "s/^ *card(.*',\([0-9.]*\),\([0-9.]*\));.*/\1 \2/p" "$D/human.html" | awk 'NR == 1 {print ($1 + $2) / 2}')
  ffmpeg -v error -y -ss "${at:-9}" -i "$H" -frames:v 1 -vf scale=1280:-2 -q:v 2 "$WORK/card.jpg" < /dev/null &&
    call POST "$API/upload/youtube/v3/thumbnails/set?videoId=$1" -H 'Content-Type: image/jpeg' --data-binary "@$WORK/card.jpg" > /dev/null && save '.thumbnail = true' && echo "thumbnail set"
}

if [ "$cmd" = thumbnail ]; then
  h=$(jq -er .human "$D/uploaded.json") || die "upload $NAME first"
  ACCESS=$(access); thumb "$h"
elif [ "$cmd" = upload ]; then
  [ -f "$H" ] && [ -f "$T" ] || die "render both videos first"
  if [ "${3:-}" = --dry-run ]; then
    echo "$T"; meta terminal ""; echo "$H"; meta human "https://youtu.be/<the terminal video>"; exit
  fi
  [ -f "$D/uploaded.json" ] || echo '{}' > "$D/uploaded.json"
  ACCESS=$(access)
  # each id is kept as soon as it exists, so a run that stops half way goes on instead of uploading twice
  t=$(jq -r '.terminal // empty' "$D/uploaded.json")
  [ -n "$t" ] || { t=$(send terminal "$T" ""); save --arg v "$t" '.terminal = $v'; }
  echo "terminal  https://youtu.be/$t  (private)"
  h=$(jq -r '.human // empty' "$D/uploaded.json")
  [ -n "$h" ] || { h=$(send human "$H" "https://youtu.be/$t"); save --arg v "$h" '.human = $v'; }
  echo "human     https://youtu.be/$h  (private)"
  if [ -f "$ROOT/out/$NAME.srt" ] && [ "$(jq -r '.captions // empty' "$D/uploaded.json")" = "" ]; then
    jq -n --arg v "$h" '{snippet: {videoId: $v, language: "en", name: ""}}' > "$WORK/cap.json"
    call POST "$API/upload/youtube/v3/captions?uploadType=multipart&part=snippet" -F "meta=@$WORK/cap.json;type=application/json" \
      -F "media=@$ROOT/out/$NAME.srt;type=application/octet-stream" > /dev/null && save '.captions = true' && echo "captions  added"
  fi
  [ "$(jq -r '.thumbnail // empty' "$D/uploaded.json")" != "" ] || thumb "$h" || echo "no thumbnail: run thumbnail $NAME later"
  echo "Now the end screen: https://studio.youtube.com/video/$h/edit"
elif [ "$cmd" = schedule ]; then
  t=$(jq -er .terminal "$D/uploaded.json") && h=$(jq -er .human "$D/uploaded.json") || die "upload $NAME first"
  # YouTube publishes at once what is scheduled for the past
  jq -en --arg at "${3:-}" '($at | fromdateiso8601) > now + 900' > /dev/null 2>&1 || die "the moment is like 2027-01-05T16:00:00Z, at least a quarter of an hour from now"
  ACCESS=$(access)
  for v in "$t" "$h"; do
    jq -n --arg v "$v" --arg at "$3" '{id: $v, status: {privacyStatus: "private", publishAt: $at, selfDeclaredMadeForKids: false, containsSyntheticMedia: false, license: "youtube", embeddable: true}}' > "$WORK/at.json"
    call PUT "$API/youtube/v3/videos?part=status" -H 'Content-Type: application/json' --data-binary "@$WORK/at.json" | jq -er '"private until " + .status.publishAt + "  https://youtu.be/" + .id'
  done
  save --arg at "$3" '.scheduled = $at'
else
  t=$(jq -er .terminal "$D/uploaded.json") && h=$(jq -er .human "$D/uploaded.json") || die "upload $NAME first"
  ACCESS=$(access)
  for v in "$t" "$h"; do
    jq -n --arg v "$v" '{id: $v, status: {privacyStatus: "public", selfDeclaredMadeForKids: false, containsSyntheticMedia: false, license: "youtube", embeddable: true}}' > "$WORK/pub.json"
    call PUT "$API/youtube/v3/videos?part=status" -H 'Content-Type: application/json' --data-binary "@$WORK/pub.json" > /dev/null; echo "public  https://youtu.be/$v"
  done
  if [ "$(jq -r '.comment // empty' "$D/uploaded.json")" = "" ]; then
    jq -n --arg v "$h" --arg s "The real commands, in a terminal: https://youtu.be/$t" '{snippet: {videoId: $v, topLevelComment: {snippet: {textOriginal: $s}}}}' > "$WORK/com.json"
    call POST "$API/youtube/v3/commentThreads?part=snippet" -H 'Content-Type: application/json' --data-binary "@$WORK/com.json" > /dev/null
    save '.comment = true'; echo "commented: pin it in https://studio.youtube.com/video/$h/comments"
  fi
fi
