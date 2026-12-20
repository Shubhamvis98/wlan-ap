define Device/FitImage
	KERNEL_SUFFIX := -uImage.itb
	KERNEL = kernel-bin | libdeflate-gzip | fit gzip $$(KDIR)/image-$$(DEVICE_DTS).dtb
	KERNEL_NAME := Image
endef

define Device/EmmcImage
	IMAGES += factory.bin sysupgrade.bin
	IMAGE/factory.bin := append-rootfs | pad-rootfs | pad-to 64k
	IMAGE/sysupgrade.bin/squashfs := append-rootfs | pad-to 64k | sysupgrade-tar rootfs=$$$$@ | append-metadata
endef

define Device/qcom_rdp433
	$(call Device/FitImage)
	$(call Device/EmmcImage)
	DEVICE_VENDOR := Qualcomm
	DEVICE_MODEL := IPQ9574-RDP433
	DEVICE_DTS_CONFIG := config-rdp433
	SOC := ipq9574
	DEVICE_PACKAGES += ath12k-firmware-qcn92xx ath12k-wifi-qcom-qcn92xx kmod-ath12k \
		mkf2fs f2fsck kmod-fs-f2fs
endef
TARGET_DEVICES += qcom_rdp433

define Device/prpl_freedom
	$(call Device/FitImage)
	$(call Device/EmmcImage)
	DEVICE_VENDOR := Prpl
	DEVICE_MODEL := Freedom
	DEVICE_DTS := ipq9574-freedom
	DEVICE_DTS_DIR := ../dts
	DEVICE_DTS_CONFIG := config@al02-c4
	SOC := ipq9574
	DEVICE_PACKAGES += ath12k-firmware-qcn92xx ath12k-wifi-qcom-qcn92xx kmod-ath12k \
		mkf2fs f2fsck kmod-fs-f2fs
endef
TARGET_DEVICES += prpl_freedom



define Device/yuncore_be880
	$(call Device/FitImage)
	DEVICE_VENDOR := Yuncore
	DEVICE_MODEL := BE880
	DEVICE_DTS := ipq9574-yuncore-be880
	DEVICE_DTS_DIR := ../dts
	DEVICE_DTS_CONFIG := config@al02-c6
	SOC := ipq9574
	BLOCKSIZE := 128k
	PAGESIZE := 2048
	KERNEL_IN_UBI := 1
	ROOTFSNAME_IN_UBI := ubi_rootfs
	IMAGES := sysupgrade.tar nand-factory.ubi
	IMAGE/sysupgrade.tar := sysupgrade-tar | append-metadata
	IMAGE/nand-factory.ubi := append-ubi
	DEVICE_PACKAGES += ath12k-wifi-yuncore-be880 ath11k-firmware-ipq9574 \
		kmod-usb-storage kmod-bootconfig wpad-openssl ucode-mod-nl80211 ucode-mod-rtnl -procd-ujail
endef
TARGET_DEVICES += yuncore_be880
