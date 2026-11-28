#!/usr/bin/env bash
#
# 把一首小样加进音乐页（在本地仓库里用）
#
#   用法：tools/add-track.sh <音频文件> "歌名" ["备注"]
#   例子：tools/add-track.sh ~/Music/demo.mp3 "小样 No.1" "手机录的，噪音有点大"
#
# 脚本做两件事：把文件复制到 audio/，往 _data/music.yml 追加一条记录。
# 之后你 git add / commit / push 就会自动部署。
#
set -euo pipefail

if [ $# -lt 2 ]; then
    echo "用法：tools/add-track.sh <音频文件> \"歌名\" [\"备注\"]" >&2
    exit 1
fi

src="$1"
title="$2"
note="${3:-}"

if [ ! -f "$src" ]; then
    echo "找不到文件：$src" >&2
    exit 1
fi

case "${src##*.}" in
    mp3|m4a|aac|ogg|wav|flac|MP3|M4A|AAC|OGG|WAV|FLAC) ;;
    *)
        echo "不认识的音频格式：${src##*.}（支持 mp3 / m4a / aac / ogg / wav / flac）" >&2
        exit 1
        ;;
esac

root="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$root/audio"

base="$(basename "$src")"
slug="$(echo "${base%.*}" | tr ' ' '-' | tr -cd 'A-Za-z0-9._-')"
[ -n "$slug" ] || slug="track-$(date +%s)"
dest="audio/${slug}.${src##*.}"

if [ -e "$root/$dest" ]; then
    echo "audio/ 里已经有同名文件：$dest" >&2
    exit 1
fi

cp "$src" "$root/$dest"
size=$(du -h "$root/$dest" | cut -f1)

yaml_escape() { printf '%s' "$1" | sed 's/"/\\"/g'; }

{
    echo ""
    echo "- title: \"$(yaml_escape "$title")\""
    echo "  file: /$dest"
    echo "  date: $(date +%Y-%m-%d)"
    if [ -n "$note" ]; then
        echo "  note: \"$(yaml_escape "$note")\""
    fi
} >> "$root/_data/music.yml"

echo "✅ 已添加：$dest（$size）"
echo "   清单：_data/music.yml"
echo ""
echo "接着执行："
echo "   git add audio _data/music.yml"
echo "   git commit -m \"music: $title\" && git push"
echo ""
echo "提醒：单个文件别超过 25MB，否则网页上传会失败。"
