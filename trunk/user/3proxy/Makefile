# https://github.com/z3APA3A/3proxy

SRC_VER  = 1.0.6.
SRC_NAME = 3proxy-$(SRC_VER)
SRC_URL  = https://github.com/z3APA3A/3proxy/releases/download/$(SRC_VER)/$(SRC_NAME).tar.gz

CFLAGS  += -g0 -fPIC

THISDIR = $(shell pwd)

all: download_test extract_test
	$(MAKE) -C $(SRC_NAME) -f Makefile.Linux

download_test:
	( if [ ! -f $(SRC_NAME).tar.gz ]; then \
		wget -t5 --timeout=20 --no-check-certificate -O $(SRC_NAME).tar.gz $(SRC_URL); \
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

clean:
	if [ -f $(SRC_NAME)/Makefile ]; then \
		$(MAKE) -C $(SRC_NAME) clean; \
	fi

romfs:
	$(ROMFSINST) $(THISDIR)/$(SRC_NAME)/bin/3proxy /usr/bin/3proxy
	$(ROMFSINST) -S $(THISDIR)/$(SRC_NAME)/bin/TransparentPlugin.ld.so /usr/lib/TransparentPlugin.ld.so
