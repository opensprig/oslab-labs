#!/usr/bin/env bash
# Walkthrough for vim-edit, done with non-interactive commands. Run on servera as student.
# In Vim you would do the same with the keys shown in the comments.
set -euo pipefail
cd ~/vimlab

sed -i 's/^port=8080$/port=9090/' app.conf        # 1  cw / r  in Vim
sed -i 's/^mode=testing$/mode=production/' app.conf  # 2  :s/testing/production/
sed -i 's/demo/shop/g' app.conf                   # 3  :%s/demo/shop/g
sed -i '/^debug=true$/d' app.conf                 # 4  dd
sed -i 's/^owner=nobody$/owner=student/' app.conf # 5
echo '# reviewed by student' >> app.conf          # 6  G o ... Esc
printf '%s\n' 'buy milk' 'call mom' 'learn vim' > todo.txt   # 8
echo 'learn vim' >> todo.txt                      # 9  yy then p
cat app.conf todo.txt
