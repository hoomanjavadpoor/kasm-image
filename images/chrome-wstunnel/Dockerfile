FROM kasmweb/chrome:1.19.0-rolling-daily

USER root

RUN curl -fsSL https://github.com/erebe/wstunnel/releases/download/v10.6.2/wstunnel_10.6.2_linux_amd64.tar.gz -o /tmp/wstunnel.tar.gz \
    && echo 'db6064cca0515b67f8652e201cff8e27553b8cbb7216b2e19241311e34868e6e  /tmp/wstunnel.tar.gz' | sha256sum -c - \
    && tar -xzf /tmp/wstunnel.tar.gz -C /usr/local/bin wstunnel \
    && chmod 0755 /usr/local/bin/wstunnel \
    && rm /tmp/wstunnel.tar.gz \
    && /usr/local/bin/wstunnel --version

RUN cp /dockerstartup/custom_startup.sh /dockerstartup/chrome_startup.sh
COPY --chmod=755 images/chrome-wstunnel/src/custom_startup.sh /dockerstartup/custom_startup.sh
COPY images/chrome-wstunnel/src/proxy.json /etc/opt/chrome/policies/managed/wstunnel.json

USER 1000
