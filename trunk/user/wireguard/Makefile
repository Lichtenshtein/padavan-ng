# https://www.wireguard.com

SRC_NAME = wireguard-tools-1.0.20260223
SRC_URL = https://git.zx2c4.com/wireguard-tools/snapshot/$(SRC_NAME).tar.gz

CFLAGS += -Os -ffunction-sections -fdata-sections -fvisibility=hidden
LDFLAGS += -Wl,--gc-sections

all: download_test extract_test config_test
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME)/src

download_test:
	( if [ ! -f $(SRC_NAME).tar.gz ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_NAME).tar.gz $(SRC_URL) || rm -f $(SRC_NAME).tar.gz; \
	fi )

extract_test:
	( if [ ! -d $(SRC_NAME) ]; then \
		tar -xf $(SRC_NAME).tar.gz; \
		if [ -d "$(shell pwd)"/patches ]; then \
			find "$(shell pwd)"/patches -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME) -p1 -i; \
		fi; \
	fi )

config_test:
	( if [ -f ./config_done ]; then \
		echo "the same configuration"; \
	else \
		touch config_done; \
	fi )

clean:
	( for i in `ls -d */`; do \
		if [ -f $$i/src/Makefile ]; then \
			$(MAKE) -C $$i/src clean; \
		fi \
	done )
	rm -f config_done

romfs:
	$(ROMFSINST) $(SRC_NAME)/src/wg /usr/sbin/wg
	$(ROMFSINST) -p +x /usr/bin/wgs.sh
	$(ROMFSINST) -p +x /usr/bin/wgc.sh
	$(ROMFSINST) -p +x /usr/bin/wg-json.sh
