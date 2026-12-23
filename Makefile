VERSION = 0.2.3
NAME = caffeinate-idle
ROOT = build/$(NAME)_$(VERSION)_all
.PHONY: test deb
test:
	sh tests/test.sh
deb: test
	install -Dm755 bin/$(NAME) $(ROOT)/usr/bin/$(NAME)
	ln -sfn caffeinate-idle $(ROOT)/usr/bin/caffeinate
	install -Dm644 LICENSE $(ROOT)/usr/share/doc/$(NAME)/copyright
	install -Dm644 README.md $(ROOT)/usr/share/doc/$(NAME)/README.md
	mkdir -p $(ROOT)/DEBIAN
	install -m755 packaging/preinst packaging/postrm $(ROOT)/DEBIAN/
	# Debian Policy 5.6.20 counts each file and link in whole KiB.
	size=$$(find $(ROOT)/usr -printf '%y %s\n' | awk '{n += ($$1=="f" || $$1=="l") ? int(($$2+1023)/1024) : 1} END {print n}'); \
	sed -e 's/@VERSION@/$(VERSION)/g' -e "s/@SIZE@/$$size/" control.in > $(ROOT)/DEBIAN/control
	dpkg-deb --root-owner-group --build $(ROOT)
