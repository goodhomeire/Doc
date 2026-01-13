#!/bin/sh

# 这是一个用于在云端远程服务器上部署Hexo博客的脚本
# 它会将当前仓库Area目录下的md文件复制到Hexo所需的目录结构中，并自动添加front-format，然后执行hexo命令
# 兼容sh终端，可在大多数Unix/Linux系统上运行

# 设置Hexo博客的根目录（根据用户实际情况调整）
HEXO_ROOT="$HOME/hexo_workspace"

# 检查是否在Linux系统上运行
if [ `uname -s` != "Linux" ]; then
    echo "此脚本仅支持Linux系统！"
    exit 1
fi

# 检查Hexo根目录是否存在
if [ ! -d "$HEXO_ROOT" ]; then
    echo "Hexo根目录不存在：$HEXO_ROOT"
    echo "请确保您已经初始化了Hexo博客，或者修改脚本中的HEXO_ROOT变量"
    exit 1
fi

# 获取当前目录
CURRENT_DIR=`pwd`

# 创建Hexo的目录结构（如果不存在）
echo "创建Hexo目录结构..."
mkdir -p "$HEXO_ROOT/source/_posts"
mkdir -p "$HEXO_ROOT/source/Area"

# 复制Area目录下的所有内容（保持目录结构）到Hexo的source目录
echo "复制Area目录内容到Hexo目录..."
# 显示当前目录和目标目录
echo "当前目录: $CURRENT_DIR"
echo "目标目录: $HEXO_ROOT/source/"
# 检查Area目录是否存在
echo "检查Area目录..."
ls -la "$CURRENT_DIR/Area"
# 检查Area目录下的assets目录
echo "检查Area目录下的assets目录..."
find "$CURRENT_DIR/Area" -name "assets" -type d | head -n 5
# 显示一些示例图片文件
echo "显示一些示例图片文件..."
find "$CURRENT_DIR/Area" -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" | head -n 5
# 复制所有assets目录，保持相对路径结构
cp -r "$CURRENT_DIR/Area" "$HEXO_ROOT/source/"
echo "复制完成，检查目标目录..."
ls -la "$HEXO_ROOT/source/Area"
# 检查目标目录下的assets目录
echo "检查目标目录下的assets目录..."
find "$HEXO_ROOT/source/Area" -name "assets" -type d | head -n 5
# 显示目标目录下的一些示例图片文件
echo "显示目标目录下的一些示例图片文件..."
find "$HEXO_ROOT/source/Area" -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" | head -n 5

# 递归查找Area目录下所有md文件并处理
echo "处理并复制Area目录下的md文件到Hexo目录..."
find "$CURRENT_DIR/Area" -name "*.md" -type f -not -path "*/node_modules/*" -not -path "*/.git/*" | while read -r md_file; do
    # 获取文件名
    filename=`basename "$md_file"`
    # 获取文件所在目录
    file_dir=`dirname "$md_file"`
    # 获取文件所在目录作为分类（相对于Area目录）
    category=`echo "$file_dir" | sed "s|$CURRENT_DIR/Area||g" | sed "s|^/||g"`
    # 将分类中的斜杠替换为空格
    category=`echo "$category" | sed "s|/| |g"`
    # 将分类中的空格替换为逗号（用于front-format）
    category_csv=`echo "$category" | sed "s| |,|g"`
    # 获取文件创建时间
    create_time=`stat -c "%y" "$md_file" | cut -d' ' -f1`
    # 获取文件相对于Area目录的路径
    relative_path=`echo "$file_dir" | sed "s|$CURRENT_DIR/Area||g" | sed "s|^/||g"`
    
    # 读取文件内容
    content=`cat "$md_file"`
    
    # 检查是否已经有front-format
    echo "$content" | grep -q "^---"
    if [ $? -ne 0 ]; then
        # 提取标题（第一个#标题）
        title=`echo "$content" | grep -m1 "^# " | sed "s/^# //g"`
        if [ -z "$title" ]; then
            # 如果没有#标题，使用文件名作为标题
            title=`echo "$filename" | sed "s/.md$//g" | sed "s/-/ /g" | sed "s/_/ /g"`
        fi
        
        # 创建新的文件内容，添加front-format
        new_content="---
title: $title
date: $create_time
categories: [$category_csv]
tags: []
---
$content"
    else
        # 已有front-format，直接使用
        new_content="$content"
    fi
    
    # 显示处理前的图片路径（用于调试）
    echo "处理文件: $filename"
    echo "相对路径: $relative_path"
    echo "处理前的部分内容:"
    echo "$new_content" | grep -E "!\[.*\]\(.*\)" | head -n 3
    
    # 处理图片路径，根据文件的相对位置调整
    # 例如：将 ![alt](assets/image.png) 转换为 ![alt](/Area/relative/path/assets/image.png)
    # 例如：将 ![alt](./assets/image.png) 转换为 ![alt](/Area/relative/path/assets/image.png)
    # 例如：将 ![alt](/assets/image.png) 转换为 ![alt](/Area/relative/path/assets/image.png)
    
    # 显示relative_path（用于调试）
    echo "Relative path for file: $relative_path"
    
    # 构建目标路径前缀
    if [ -z "$relative_path" ]; then
        # 文件在Area根目录下
        target_prefix="/Area"
    else
        # 文件在Area子目录下
        target_prefix="/Area/$relative_path"
    fi
    
    echo "Target path prefix: $target_prefix"
    
    # 处理图片路径，使用单引号包裹正则表达式，确保正确匹配
    # 第一步：处理 ./assets/ 格式
    echo "处理 ./assets/ 格式..."
    new_content=$(echo "$new_content" | sed 's|!\[\([^]]*\)\](\./assets/\([^)]*\))|!\[\1\]('"$target_prefix"'/assets/\2)|g')
    
    # 第二步：处理 assets/ 格式
    echo "处理 assets/ 格式..."
    new_content=$(echo "$new_content" | sed 's|!\[\([^]]*\)\](assets/\([^)]*\))|!\[\1\]('"$target_prefix"'/assets/\2)|g')
    
    # 第三步：处理 /assets/ 格式
    echo "处理 /assets/ 格式..."
    new_content=$(echo "$new_content" | sed 's|!\[\([^]]*\)\](/assets/\([^)]*\))|!\[\1\]('"$target_prefix"'/assets/\2)|g')
    
    # 显示处理后的图片路径（用于调试）
    echo "处理后的部分内容:"
    echo "$new_content" | grep -E "!\[.*\]\(.*\)" | head -n 3
    echo ""
    
    # 将处理后的文件保存到Hexo的source/_posts目录
    echo "$new_content" > "$HEXO_ROOT/source/_posts/$filename"
done

# 切换到Hexo根目录
cd "$HEXO_ROOT"

# 检查Hexo的source目录结构
echo "检查Hexo的source目录结构..."
ls -la "$HEXO_ROOT/source"
# 检查生成前的图片文件
echo "检查生成前的图片文件..."
find "$HEXO_ROOT/source/Area" -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" | head -n 5

# 生成静态页面
echo "生成静态页面..."
hexo clean
hexo generate

# 检查生成后的public目录结构
echo "检查生成后的public目录结构..."
ls -la "$HEXO_ROOT/public"
# 检查生成后的assets目录
echo "检查生成后的assets目录..."
find "$HEXO_ROOT/public" -name "assets" -type d | head -n 5
# 检查生成后的图片文件
echo "检查生成后的图片文件..."
find "$HEXO_ROOT/public" -name "*.png" -o -name "*.jpg" -o -name "*.jpeg" | head -n 5

# 部署到GitHub Pages或其他目标
echo "部署博客..."
hexo deploy

echo "博客部署完成！"
