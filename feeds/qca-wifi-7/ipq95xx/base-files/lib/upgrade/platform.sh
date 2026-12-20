. /lib/functions/system.sh

RAMFS_COPY_BIN='fw_printenv fw_setenv'
RAMFS_COPY_DATA='/etc/fw_env.config /var/lock/fw_printenv.lock'

platform_check_image() {
	local magic_long="$(get_magic_long "$1")"
	board=$(board_name)
	case $board in
	qcom,rdp433|\
	prpl,freedom)
		[ "$magic_long" = "73797375" ] && return 0
		;;
	yuncore,be880)
		# the sysupgrade tar directory uses "_" in place of ","
		nand_do_platform_check "${board//,/_}" "$1"
		return $?
		;;
	esac
	return 1
}

platform_do_upgrade() {
	board=$(board_name)
	case $board in
	qcom,rdp433|\
	prpl,freedom)
		kernelname="0:HLOS"
		rootfsname="rootfs"
		mmc_do_upgrade "$1"
		;;
	yuncore,be880)
		# QSDK dual-boot: write the inactive rootfs/rootfs_1 and let the
		# bootconfig driver flip the BOOTCONFIG partitions.
		CI_UBIPART="rootfs"
		# QSDK U-Boot boots with root=mtd:ubi_rootfs
		CI_ROOTPART="ubi_rootfs"
		# always put the kernel in a UBI volume; with gluebi the running
		# slot's "kernel" volume shows up as an mtd and would be picked
		CI_IPQ807X=1
		if [ -f /proc/boot_info/bootconfig0/rootfs/upgradepartition ]; then
			CI_UBIPART="$(cat /proc/boot_info/bootconfig0/rootfs/upgradepartition)"
			CI_BOOTCFG=1
		elif [ -f /proc/boot_info/bootconfig1/rootfs/upgradepartition ]; then
			CI_UBIPART="$(cat /proc/boot_info/bootconfig1/rootfs/upgradepartition)"
			CI_BOOTCFG=1
		fi
		nand_upgrade_tar "$1"
		;;
	esac
}
