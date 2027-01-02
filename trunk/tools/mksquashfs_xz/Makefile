# https://github.com/plougher/squashfs-tools
# https://github.com/tukaani-project/xz

VER_SQUASHFS = 4.7.5
SRC_NAME1    = squashfs-tools-$(VER_SQUASHFS)
SRC_ARCHIVE1 = $(SRC_NAME1).tar.gz
SRC_URL1     = https://github.com/plougher/squashfs-tools/archive/refs/tags/$(VER_SQUASHFS).tar.gz

VER_XZ       = 5.8.5
SRC_NAME2    = xz-$(VER_XZ)
SRC_ARCHIVE2 = $(SRC_NAME2).tar.gz
SRC_URL2     = https://github.com/tukaani-project/xz/archive/refs/tags/v$(VER_XZ).tar.gz

THISDIR      = $(shell pwd)

all: download_test extract_test config_xz build_xz build_squashfs

download_test:
	@if [ ! -f $(SRC_ARCHIVE1) ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_ARCHIVE1) $(SRC_URL1) \
			|| rm -f $(SRC_ARCHIVE1); \
	fi
	@if [ ! -f $(SRC_ARCHIVE2) ]; then \
		wget -t5 -T20 --no-check-certificate -O $(SRC_ARCHIVE2) $(SRC_URL2) \
			|| rm -f $(SRC_ARCHIVE2); \
	fi

extract_test:
	@if [ ! -d $(SRC_NAME1) ]; then \
		tar xzf $(SRC_ARCHIVE1); \
		if [ -d "$(THISDIR)/patches_squashfs" ]; then \
			find "$(THISDIR)/patches_squashfs" -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME1)/squashfs-tools -p1 -i; \
		fi; \
	fi
	@if [ ! -d $(SRC_NAME2) ]; then \
		tar xzf $(SRC_ARCHIVE2); \
		if [ -d "$(THISDIR)/patches_xz" ]; then \
			find "$(THISDIR)/patches_xz" -type f -name "*.patch" -print0 \
			  | sort -z \
			  | xargs -r -t -0 -n 1 patch -d $(SRC_NAME2) -p1 -i; \
		fi; \
	fi

config_xz:
	@if [ -f ./config_xz_done ] && [ -f $(SRC_NAME2)/Makefile ] && grep -q "$$(pwd)" $(SRC_NAME2)/Makefile 2>/dev/null; then \
		echo "the same configuration"; \
	else \
		$(MAKE) configure_xz && touch config_xz_done; \
	fi

configure_xz:
	( cd $(SRC_NAME2) && \
	./autogen.sh --no-po4a && \
	./configure \
		--disable-doc \
		--disable-shared \
		--disable-werror \
		--disable-xz \
		--disable-xzdec \
		--disable-lzmadec \
		--disable-lzmainfo \
		--with-pic \
		CFLAGS="-O2 -std=c99" \
	)

build_xz:
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME2)

build_squashfs:
	$(MAKE) -j$(HOST_NCPU) -C $(SRC_NAME1)/squashfs-tools XZUTILSDIR=$(THISDIR)/$(SRC_NAME2)
	cp -f $(SRC_NAME1)/squashfs-tools/mksquashfs ./
	cp -f $(SRC_NAME1)/squashfs-tools/unsquashfs ./

clean:
	@if [ -f $(SRC_NAME2)/Makefile ]; then \
		$(MAKE) -C $(SRC_NAME2) distclean; \
	fi
	@if [ -f $(SRC_NAME1)/squashfs-tools/Makefile ]; then \
		$(MAKE) -C $(SRC_NAME1)/squashfs-tools clean; \
	fi
	rm -f config_xz_done mksquashfs unsquashfs

.PHONY: all download_test extract_test config_xz configure_xz build_xz build_squashfs clean
