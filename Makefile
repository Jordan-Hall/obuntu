.PHONY: all quickshell debs repo iso test clean

all: quickshell debs repo iso test

quickshell:
	./scripts/build-quickshell-deb.sh

debs:
	./scripts/build-debs.sh

repo: debs
	./scripts/build-apt-repo.sh

iso: repo
	./scripts/build-iso.sh

test:
	./tests/verify-packages.sh
	./tests/verify-iso.sh

clean:
	rm -rf build/stage build/apt-repo dist/*.iso dist/*.sha256
