.pragma library

// Reads `nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits`.
// Both values are -1 when there is no usable reading.
function parse(text) {
    var match = /^\s*(\d+(?:\.\d+)?)\s*,\s*(\d+(?:\.\d+)?)\s*$/.exec(String(text || "").split("\n")[0]);
    if (!match) return { usage: -1, temp: -1 };
    return { usage: Math.round(match[1]), temp: Math.round(match[2]) };
}
