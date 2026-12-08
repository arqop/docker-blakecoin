# syntax=docker/dockerfile:1
FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
      autoconf automake build-essential ca-certificates curl libboost-dev \
      libevent-dev libsqlite3-dev libtool pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN curl --fail --silent --show-error --location --retry 3 \
      https://codeload.github.com/arqop/Blakecoin/tar.gz/ec31d52c84efddf8d53f867fb58b44c5c64628bb -o /tmp/blakecoin-source.tar.gz \
    && echo '9c51f34510ec905e51b2edf69d62d5d4a6d04906b807ab843943da5b93ff99b8  /tmp/blakecoin-source.tar.gz' | sha256sum --check --strict \
    && tar -xzf /tmp/blakecoin-source.tar.gz --strip-components=1 \
    && rm /tmp/blakecoin-source.tar.gz

# Legacy wallet support uses the same Berkeley DB release and patch as upstream.
RUN curl --fail --silent --show-error --location --retry 3 \
      https://download.oracle.com/berkeley-db/db-4.8.30.NC.tar.gz -o /tmp/bdb.tar.gz \
    && echo '12edc0df75bf9abd7f82f821795bcee50f42cb2e5f76a6a281b85732798364ef  /tmp/bdb.tar.gz' | sha256sum --check --strict \
    && mkdir /tmp/bdb \
    && tar -xzf /tmp/bdb.tar.gz -C /tmp/bdb --strip-components=1 \
    && cd /tmp/bdb \
    && patch -p1 < /src/depends/patches/bdb/clang_cxx_11.patch \
    && cp /src/depends/config.guess /src/depends/config.sub dist/ \
    && cd build_unix \
    && ../dist/configure --prefix=/opt/bdb --enable-cxx --disable-shared --disable-replication --with-pic \
    && make -j4 libdb_cxx-4.8.a libdb-4.8.a \
    && make install_include install_lib \
    && rm -rf /tmp/bdb /tmp/bdb.tar.gz

RUN sh autogen.sh \
    && ./configure --without-gui --without-miniupnpc --without-natpmp \
      --enable-wallet --with-bdb --with-sqlite --disable-tests --disable-bench \
      BDB_CFLAGS="-I/opt/bdb/include" BDB_LIBS="/opt/bdb/lib/libdb_cxx-4.8.a" CXXFLAGS="-O2" \
    && make -j6 -C src blakecoind blakecoin-cli \
    && install -s -Dm755 src/blakecoind /out/bin/blakecoind \
    && install -s -Dm755 src/blakecoin-cli /out/bin/blakecoin-cli

FROM debian:bookworm-slim
LABEL org.opencontainers.image.source="https://github.com/arqop/docker-blakecoin" \
      org.opencontainers.image.documentation="https://github.com/arqop/Blakecoin" \
      org.opencontainers.image.revision="ec31d52c84efddf8d53f867fb58b44c5c64628bb" \
      org.opencontainers.image.version="0.25.2"
RUN apt-get update && apt-get install -y --no-install-recommends \
      libevent-2.1-7 libevent-pthreads-2.1-7 libsqlite3-0 libstdc++6 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 --user-group --shell /usr/sbin/nologin blakecoin
COPY --from=build /out/bin/ /usr/local/bin/
RUN blakecoind --version && blakecoin-cli --version
COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/
ENV HOME=/home/blakecoin
USER blakecoin
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["blakecoind", "-daemon=0", "-printtoconsole", "-prune=0", "-assumevalid=0", "-addnode=seed.blakecoin.org:8773", "-addnode=eu3.blakecoin.com:8773"]
