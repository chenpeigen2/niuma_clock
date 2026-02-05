#!/bin/bash

# 牛马时钟 - Flutter运行脚本
# 在安卓设备上运行此应用

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}   牛马时钟 - Flutter运行脚本${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# 项目目录
PROJECT_DIR="/home/chenpeigen/code/niuma_clock"

# 检查项目目录是否存在
if [ ! -d "$PROJECT_DIR" ]; then
    echo -e "${RED}错误: 项目目录不存在: $PROJECT_DIR${NC}"
    exit 1
fi

# 切换到项目目录
cd "$PROJECT_DIR"

# 检查Flutter是否安装
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}错误: Flutter 未安装或不在PATH中${NC}"
    echo "请确保Flutter已正确安装"
    exit 1
fi

echo -e "${GREEN}✓ Flutter 已找到${NC}"

# 检查并获取依赖
echo ""
echo -e "${YELLOW}正在检查依赖...${NC}"
flutter pub get

echo -e "${GREEN}✓ 依赖已更新${NC}"

# 检查Android设备连接
echo ""
echo -e "${YELLOW}正在检查安卓设备...${NC}"

# 获取连接的设备
DEVICES=$(flutter devices 2>/dev/null | grep -E "android|Android" || echo "")

if [ -z "$DEVICES" ]; then
    echo -e "${RED}未检测到安卓设备！${NC}"
    echo ""
    echo "请执行以下步骤:"
    echo -e "${BLUE}1. 在手机上启用开发者选项${NC}"
    echo -e "${BLUE}2. 启用USB调试${NC}"
    echo -e "${BLUE}3. 用USB线连接电脑${NC}"
    echo -e "${BLUE}4. 在手机上授权该电脑${NC}"
    echo ""
    echo "等待设备连接后按 Enter 继续..."
    read -r
fi

# 显示可用设备
echo ""
echo -e "${GREEN}可用设备:${NC}"
flutter devices

# 获取第一个安卓设备
ANDROID_DEVICE=$(flutter devices 2>/dev/null | grep -i android | head -1 | awk '{print $1}' || echo "")

if [ -z "$ANDROID_DEVICE" ]; then
    echo -e "${RED}错误: 未找到安卓设备${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✓ 检测到设备: $ANDROID_DEVICE${NC}"

# 构建并运行
echo ""
echo -e "${YELLOW}正在构建并运行应用...${NC}"
echo -e "${YELLOW}这可能需要几分钟时间，请耐心等待...${NC}"
echo ""

# 运行Flutter应用
flutter run -d "$ANDROID_DEVICE"

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}   应用运行完成！${NC}"
echo -e "${GREEN}================================${NC}"
