const el = id => document.getElementById(id);
const base = location.origin + location.pathname;
const fragment = location.hash.slice(1);
history.replaceState(null, "", base);
const limit = 12 * 1024 * 1024;
let peer, channel, timer, localOK, remoteOK, selected, receiving, previewURL;
let sending = false;
let ready = false;

function report(message) {
  el("status").textContent = message;
}

function show(panel, title, text) {
  for (const section of document.querySelectorAll("section")) section.hidden = section.id !== panel;
  el("heading").textContent = title;
  el("intro").textContent = text;
  el("reset").hidden = false;
  report("");
}

function stop(message) {
  clearTimeout(timer);
  if (channel) channel.onclose = null;
  peer?.close();
  ready = false;
  receiving = selected = null;
  show("", "Connection ended", message);
  el("reset").textContent = "Start again";
  if (el("save").href) {
    el("transfer").hidden = false;
    el("select").hidden = true;
  }
}

el("reset").onclick = () => location.reload();
el("copy").onclick = async () => {
  try {
    await navigator.clipboard.writeText(el("outgoing").value);
    report("Link copied. Send it privately to your other device.");
  } catch {
    el("outgoing").select();
    report("Copy the selected link and send it privately.");
  }
};

function bindChannel(data) {
  channel = data;
  channel.binaryType = "arraybuffer";
  channel.onclose = () => stop("Your other device disconnected.");
  channel.onmessage = event => receive(event.data).catch(() => stop("The transfer was interrupted."));
  channel.onopen = async () => {
    const descriptions = [peer.localDescription, peer.remoteDescription];
    const fingerprints = descriptions.map(d => d.sdp.match(/a=fingerprint:sha-256 ([0-9A-F:]+)/i)[1]).sort();
    const hash = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(fingerprints.join("|")));
    if (channel.readyState !== "open") return;
    const digits = String(new DataView(hash).getUint32(0) % 1000000).padStart(6, "0");
    el("digits").textContent = digits.slice(0,3) + " " + digits.slice(3);
    show("verify", "Check both screens", "Confirm on both devices only if the numbers match. Cancel if they differ.");
  };
}

async function connect(invite) {
  show("exchange", "Preparing link…", "Keep this tab open.");
  peer = new RTCPeerConnection({ iceServers: [] });
  timer = setTimeout(() => stop("Pairing timed out. Create a new invite and try again."), 300000);
  peer.onconnectionstatechange = () => {
    if (peer.connectionState === "failed") stop("Use the same Wi-Fi and check that local connections are allowed.");
  };
  if (invite) {
    peer.ondatachannel = event => bindChannel(event.channel);
    await peer.setRemoteDescription(invite);
  } else {
    bindChannel(peer.createDataChannel("image"));
  }
  await peer.setLocalDescription(invite ? await peer.createAnswer() : await peer.createOffer());
  if (peer.iceGatheringState !== "complete") {
    await new Promise(resolve => {
      peer.onicegatheringstatechange = () => {
        if (peer.iceGatheringState === "complete") resolve();
      };
      setTimeout(resolve, 8000);
    });
  }
  if (peer.signalingState === "closed") return;
  const link = base + "#" + btoa(JSON.stringify(peer.localDescription.toJSON()));
  el("outgoing").value = link;
  el("outbox").hidden = false;
  el("inbox").hidden = !!invite;
  el("prompt").textContent = "Paste reply from the other device";
  el("incoming").value = "";
  el("apply").textContent = "Connect";
  show("exchange", invite ? "Send your reply" : "Invite a device", invite
    ? "Copy this link back to the first device. Paste it in the original tab. Leave this screen open."
    : "Send this private link to your other browser. Paste its reply below within five minutes.");
}

function parseLink(link, type) {
  const raw = link.trim();
  if (!raw.startsWith(base + "#") || raw.length > 32000) throw Error();
  const value = JSON.parse(atob(raw.slice(base.length + 1)));
  if (value.type !== type || typeof value.sdp !== "string" ||
      !value.sdp.includes("m=application ") || /m=(audio|video) /.test(value.sdp)) throw Error();
  return {type, sdp:value.sdp};
}

el("create").onclick = () => connect().catch(() => stop("Could not create a link. Try a browser with WebRTC support."));
el("join").onclick = () => {
  show("exchange", "Join a device", "Paste a private invite from your other browser.");
  el("inbox").hidden = false;
};
el("apply").onclick = async () => {
  const answering = !peer;
  let description;
  try {
    description = parseLink(el("incoming").value, answering ? "offer" : "answer");
  } catch {
    report(answering ? "Paste the full invite link." : "Paste the reply link from the other device.");
    return;
  }
  try {
    if (answering) await connect(description);
    else {
      show("", "Connecting…", "Keep both pages open on the same Wi-Fi.");
      await peer.setRemoteDescription(description);
      clearTimeout(timer);
      timer = setTimeout(() => {
        if (channel.readyState !== "open") {
          stop("The browsers could not reach each other. Check local network access, avoid guest Wi-Fi, and try a fresh invite.");
        } else if (!ready) {
          timer = setTimeout(() => stop("Confirmation expired. Create a new invite."), 270000);
        }
      }, 30000);
    }
  } catch {
    stop("Could not connect. Start again with a fresh invite.");
  }
};

function checkPair() {
  if (!localOK || !remoteOK) return;
  clearTimeout(timer);
  ready = true;
  show("transfer", "Devices paired", "Choose a reference to send, or wait for an image from the other browser.");
  el("reset").textContent = "Disconnect";
}
el("confirm").onclick = () => {
  channel.send("confirmed");
  localOK = true;
  el("confirm").disabled = true;
  report("Waiting for the other device…");
  checkPair();
};

async function preview(file, incoming) {
  if (!file.size || file.size > limit || !["image/png","image/jpeg"].includes(file.type)) throw Error();
  const url = URL.createObjectURL(file);
  const image = new Image();
  image.src = url;
  try {
    await image.decode();
    if (Math.max(image.naturalWidth, image.naturalHeight) > 4096) throw Error();
  } catch (error) {
    URL.revokeObjectURL(url);
    throw error;
  }
  if (previewURL) URL.revokeObjectURL(previewURL);
  previewURL = url;
  el("preview").src = url;
  el("preview").hidden = false;
  el("save").hidden = !incoming;
  el("send").hidden = incoming;
  selected = incoming ? null : file;
  if (incoming) {
    el("save").href = url;
    el("save").download = file.type === "image/png" ? "reference.png" : "reference.jpg";
  } else el("save").removeAttribute("href");
}

el("select").onclick = () => el("file").click();
el("file").onchange = async event => {
  const file = event.target.files[0];
  event.target.value = "";
  if (!file || receiving || sending) return;
  try {
    await preview(file, false);
    report("Ready to send.");
  } catch {
    report("Choose a valid PNG or JPEG within the size limits.");
  }
};

function busy(value) {
  el("select").disabled = el("send").disabled = value;
}

el("send").onclick = async () => {
  if (!ready || sending || receiving || !selected) return;
  sending = true;
  busy(true);
  try {
    const file = selected;
    channel.send(JSON.stringify({size:file.size, type:file.type}));
    for (let offset = 0; offset < file.size; offset += 16384) {
      while (channel.bufferedAmount > 262144 && channel.readyState === "open") {
        await new Promise(resolve => setTimeout(resolve, 30));
      }
      channel.send(await file.slice(offset, offset + 16384).arrayBuffer());
      report("Sending " + Math.min(100, Math.round((offset + 16384) * 100 / file.size)) + "%");
    }
    channel.send("end");
  } catch {
    stop("Could not finish sending. Pair again to retry.");
  }
};

async function receive(data) {
  if (data === "confirmed" && !remoteOK) {
    remoteOK = true;
    checkPair();
    return;
  }
  if (!ready) throw Error();
  if (sending && (data === "received" || data === "rejected")) {
    sending = false;
    busy(false);
    report(data === "received" ? "Image received on the other device." : "The other device could not open this image.");
    return;
  }
  if (sending) return stop("Both devices tried to send. Reconnect and send one image at a time.");
  if (!receiving) {
    const {size,type} = JSON.parse(data);
    if (!Number.isInteger(size) || size < 1 || size > limit || !["image/png","image/jpeg"].includes(type)) throw Error();
    receiving = {size,type,parts:[],bytes:0};
    busy(true);
  } else if (data === "end" && receiving.bytes === receiving.size) {
    const file = new Blob(receiving.parts, {type:receiving.type});
    try {
      await preview(file, true);
      channel.send("received");
      report("Image received. Save it before the next transfer.");
    } catch {
      channel.send("rejected");
      report("Could not open this image. Check the file type and dimensions.");
    }
    receiving = null;
    busy(false);
  } else {
    if (!(data instanceof ArrayBuffer) || !data.byteLength || receiving.parts.length >= 768 ||
        receiving.bytes + data.byteLength > receiving.size) throw Error();
    receiving.parts.push(data);
    receiving.bytes += data.byteLength;
    report("Receiving " + Math.round(100 * receiving.bytes / receiving.size) + "%");
  }
}

if (fragment) {
  el("join").click();
  el("incoming").value = base + "#" + fragment;
  report("Check who sent the invite before creating a reply.");
}
