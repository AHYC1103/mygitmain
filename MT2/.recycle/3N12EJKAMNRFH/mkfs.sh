#!/bin/bash
set -euo pipefail

TMPDIR=$(mktemp -d ./tmpXXXX)
cleanup() {
    rm -rf "$TMPDIR"
    echo -e "\n临时目录已自动清理完成"
}
trap cleanup EXIT

RAW_FS=(
    "1:ext2"
    "2:ext3"
    "3:ext4"
    "4:fat16"
    "5:vfat32"
    "6:exfat"
    "7:ntfs"
    "8:f2fs"
    "9:xfs"
    "10:btrfs"
    "11:jfs"
    "12:reiserfs"
    "13:minix"
    "14:ufs"
    "15:ocfs2"
    "16:gfs2"
    "17:affs"
    "18:hfs"
)

PACK_FS=(
    "1:erofs"
    "2:squashfs"
    "3:jffs2"
    "4:ubifs"
    "5:yaffs2"
    "6:iso9660"
    "7:cramfs"
    "8:udf"
)

show_main_menu() {
    clear
    echo "==================== 全文件系统镜像生成器 ===================="
    echo "1. 分类一 RAW块设备镜像（18种完整保留）"
    echo "2. 分类二 打包只读镜像（8种完整保留）"
    echo "3. 单独生成 swap.img 交换分区"
    echo "4. 一键生成全部（缺失工具自动跳过）"
    echo "0. 退出脚本"
    echo "=============================================================="
    read -p "请输入功能序号：" main_opt
}

# 系统标配工具，无容错、无多余警告
make_raw_stable() {
    local fs_name="$1"
    case "$fs_name" in
        ext2)
            echo "生成 ext2.img"
            dd if=/dev/zero of=ext2.img bs=1K count=16 status=none
            mkfs.ext2 -F ext2.img >/dev/null 2>&1
            ;;
        ext3)
            echo "生成 ext3.img"
            dd if=/dev/zero of=ext3.img bs=1K count=16 status=none
            mkfs.ext3 -F ext3.img >/dev/null 2>&1
            ;;
        ext4)
            echo "生成 ext4.img"
            dd if=/dev/zero of=ext4.img bs=1K count=16 status=none
            mkfs.ext4 -F ext4.img >/dev/null 2>&1
            ;;
        fat16)
            echo "生成 fat.img(FAT16)"
            dd if=/dev/zero of=fat.img bs=1K count=64 status=none
            mkfs.fat -F16 fat.img >/dev/null 2>&1
            ;;
        vfat32)
            echo "生成 vfat.img(FAT32)"
            dd if=/dev/zero of=vfat.img bs=1K count=128 status=none
            mkfs.vfat vfat.img >/dev/null 2>&1
            ;;
        exfat)
            echo "生成 exfat.img"
            dd if=/dev/zero of=exfat.img bs=1K count=128 status=none
            mkfs.exfat exfat.img >/dev/null 2>&1
            ;;
        ntfs)
            echo "生成 ntfs.img"
            dd if=/dev/zero of=ntfs.img bs=1M count=1 status=none
            mkfs.ntfs -f ntfs.img >/dev/null 2>&1
            ;;
        f2fs)
            echo "生成 f2fs.img"
            dd if=/dev/zero of=f2fs.img bs=1M count=4 status=none
            mkfs.f2fs f2fs.img >/dev/null 2>&1
            ;;
        xfs)
            echo "生成 xfs.img"
            dd if=/dev/zero of=xfs.img bs=1M count=16 status=none
            mkfs.xfs xfs.img >/dev/null 2>&1
            ;;
        btrfs)
            echo "生成 btrfs.img"
            dd if=/dev/zero of=btrfs.img bs=1M count=32 status=none
            mkfs.btrfs btrfs.img >/dev/null 2>&1
            ;;
        jfs)
            echo "生成 jfs.img"
            dd if=/dev/zero of=jfs.img bs=1K count=64 status=none
            mkfs.jfs jfs.img >/dev/null 2>&1
            ;;
        reiserfs)
            echo "生成 reiserfs.img"
            dd if=/dev/zero of=reiserfs.img bs=1M count=4 status=none
            mkfs.reiserfs reiserfs.img >/dev/null 2>&1
            ;;
        ocfs2)
            echo "生成 ocfs2.img"
            dd if=/dev/zero of=ocfs2.img bs=1M count=16 status=none
            mkfs.ocfs2 ocfs2.img >/dev/null 2>&1
            ;;
        gfs2)
            echo "生成 gfs2.img"
            dd if=/dev/zero of=gfs2.img bs=1M count=32 status=none
            mkfs.gfs2 -p lock_nolock gfs2.img >/dev/null 2>&1
            ;;
    esac
}

# 冷门大概率缺失，加容错提示
make_raw_rare() {
    local fs_name="$1"
    case "$fs_name" in
        minix)
            echo "生成 minix.img"
            dd if=/dev/zero of=minix.img bs=1K count=8 status=none
            mkfs.minix minix.img >/dev/null 2>&1 || echo "【跳过】mkfs.minix 未安装"
            ;;
        ufs)
            echo "生成 ufs.img"
            dd if=/dev/zero of=ufs.img bs=1M count=4 status=none
            mkfs.ufs ufs.img >/dev/null 2>&1 || echo "【跳过】mkfs.ufs 无arm安装包"
            ;;
        affs)
            echo "生成 affs.img"
            dd if=/dev/zero of=affs.img bs=1M count=2 status=none
            mkfs.affs affs.img >/dev/null 2>&1 || echo "【跳过】mkfs.affs 无arm安装包"
            ;;
        hfs)
            echo "生成 hfs.img"
            dd if=/dev/zero of=hfs.img bs=1M count=4 status=none
            mkfs.hfs hfs.img >/dev/null 2>&1 || echo "【跳过】mkfs.hfs 无arm安装包"
            ;;
    esac
}

make_raw() {
    local fs_name="$1"
    case "$fs_name" in
        ext2|ext3|ext4|fat16|vfat32|exfat|ntfs|f2fs|xfs|btrfs|jfs|reiserfs|ocfs2|gfs2)
            make_raw_stable "$fs_name"
            ;;
        minix|ufs|affs|hfs)
            make_raw_rare "$fs_name"
            ;;
    esac
}
make_pack() {
    local fs_name="$1"
    echo "hello" > "$TMPDIR/hello.txt"
    case "$fs_name" in
        erofs)
            echo "生成 erofs.img"
            mkfs.erofs "$TMPDIR" erofs.img 2>/dev/null
            ;;
        squashfs)
            echo "生成 squashfs.img"
            mksquashfs "$TMPDIR" squashfs.img -noappend 2>/dev/null
            ;;
        jffs2)
            echo "生成 jffs2.img"
            mkfs.jffs2 -d "$TMPDIR" -o jffs2.img 2>/dev/null
            ;;
        ubifs)
            echo "生成 ubifs.img"
            mkfs.ubifs -r "$TMPDIR" -o ubifs.img 2>/dev/null
            ;;
        iso9660)
            echo "生成 iso9660.img"
            genisoimage -o iso9660.img "$TMPDIR" 2>/dev/null
            ;;
        udf)
            echo "生成 udf.img"
            genisoimage -udf -o udf.img "$TMPDIR" 2>/dev/null
            ;;
        yaffs2)
            echo "生成 yaffs2.img"
            mkfs.yaffs2 "$TMPDIR" yaffs2.img 2>/dev/null || echo "【跳过】mkfs.yaffs2 无官方包"
            ;;
        cramfs)
            echo "生成 cramfs.img"
            mkfs.cramfs "$TMPDIR" cramfs.img 2>/dev/null || echo "【跳过】mkfs.cramfs 工具缺失"
            ;;
    esac
}

submenu_raw() {
    echo -e "\n========== RAW镜像列表 =========="
    for item in "${RAW_FS[@]}"; do echo "$item"; done
    echo "a=全部生成 | q=返回"
    read -p "输入序号/a/q：" sel
    if [[ "$sel" == "q" ]]; then return; fi
    if [[ "$sel" == "a" ]]; then
        for entry in "${RAW_FS[@]}"; do make_raw "${entry#*:}"; done
        echo "✅ RAW全部执行完毕"
        return
    fi
    idx=$((sel-1))
    make_raw "${RAW_FS[$idx]#*:}"
    echo "✅ 单镜像完成"
}

submenu_pack() {
    echo -e "\n========== 打包镜像列表 =========="
    for item in "${PACK_FS[@]}"; do echo "$item"; done
    echo "a=全部生成 | q=返回"
    read -p "输入序号/a/q：" sel
    if [[ "$sel" == "q" ]]; then return; fi
    if [[ "$sel" == "a" ]]; then
        for entry in "${PACK_FS[@]}"; do make_pack "${entry#*:}"; done
        echo "✅ 打包镜像全部执行完毕"
        return
    fi
    idx=$((sel-1))
    make_pack "${PACK_FS[$idx]#*:}"
    echo "✅ 单镜像完成"
}

make_swap() {
    echo "生成 swap.img"
    dd if=/dev/zero of=swap.img bs=1M count=1 status=none
    mkswap swap.img >/dev/null 2>&1
    echo "✅ swap.img 完成"
}

make_all() {
    echo "===== 批量生成全部RAW ====="
    for entry in "${RAW_FS[@]}"; do make_raw "${entry#*:}"; done
    echo -e "\n===== 批量生成全部打包 ====="
    for entry in "${PACK_FS[@]}"; do make_pack "${entry#*:}"; done
    echo -e "\n===== 生成swap ====="
    make_swap
    echo -e "\n===== 全部生成完成 ====="
    ls -lh *.img
}

while true; do
    show_main_menu
    case "$main_opt" in
        1) submenu_raw ;;
        2) submenu_pack ;;
        3) make_swap ;;
        4) make_all ;;
        0) echo "退出"; exit 0 ;;
        *) echo "输入错误，回车返回" && read ;;
    esac
    echo -e "\n回车回到主菜单"
    read
done