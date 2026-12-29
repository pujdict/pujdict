set -e

export PATH=$PATH:$PWD/node_modules/.bin
cd src/.vuepress/public/data

if [ -d pujbase ]; then
  git pull || exit 1
else
  origin=$(git remote get-url origin)
  git clone --depth 1 ${origin%/*}/pujbase.git || exit 1
fi

pushd pujbase
bash build_dist.sh
popd

# .pbz 是 gzip 压缩的 Protobuf 数据，使用自定义后缀以减少 IDM 接管下载的情况。
for name in entries accents phrases; do
  if [ -f "pujbase/dist/$name.pb" ]; then
    gzip -9 -f -c "pujbase/dist/$name.pb" > "pujbase/dist/$name.pbz"
  fi
done

bash generate_protobuf.sh

python3 generate_font.py < /dev/null
