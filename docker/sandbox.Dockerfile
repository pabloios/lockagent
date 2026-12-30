FROM python:3.15-slim@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a
RUN apt-get update && apt-get install -y --no-install-recommends strace && rm -rf /var/lib/apt/lists/*
COPY --chmod=0444 engine/sandbox.py engine/mcp_probe.py engine/egress_proxy.py engine/egress_policy.py engine/egress_tls.py /opt/lockagent/engine/
RUN chmod 0555 /opt/lockagent /opt/lockagent/engine \
  && useradd --uid 1000 --no-create-home --home-dir /home/agent agent \
  && mkdir -p /lockagent/out && chmod 0700 /lockagent \
  && printf 'lockagent-sandbox-v1\n' > /etc/lockagent-sandbox \
  && chmod 0444 /etc/lockagent-sandbox
ENV PYTHONPATH=/opt/lockagent
# PID 1 is root so that it can trace a workload it has dropped to the agent user.
USER 0:0
# -P: never import from the working directory, which holds the untrusted repository.
ENTRYPOINT ["python3", "-P", "-m", "engine.sandbox"]
