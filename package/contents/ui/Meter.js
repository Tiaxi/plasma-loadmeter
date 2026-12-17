.pragma library

function cpuModel(line) {
    return line.replace(/^(model name|Hardware)\s*:\s*/i, "")
               .replace(/\s+\d+-Core Processor\s*$/i, "")
               .replace(/\s+/g, " ").trim()
}

function gpuModel(name) {
    // Plasma appends a specific board name after the chipset on some cards.
    const board = name.match(/\]\s+\((.+)\)$/)
    return board ? board[1] : name
}

function gpuChoices(devices, selected, automatic, unavailable) {
    const choices = [{id: "", label: automatic}].concat(devices)
    if (selected && !devices.some(d => d.id === selected))
        choices.push({id: selected, label: selected + " (" + unavailable + ")"})
    return choices
}

function selectedGpu(devices, selected) {
    return selected ? devices.find(d => d.id === selected) : devices[0]
}

function appendSample(history, value) {
    return history.slice(-299).concat([value])
}

function stats(history, seconds) {
    const samples = history.slice(-seconds).filter(x => x !== null)
    if (!samples.length)
        return {average: "—", peak: "—"}
    return {
        average: Math.round(samples.reduce((a, b) => a + b, 0) / samples.length) + "%",
        peak: Math.round(Math.max(...samples)) + "%"
    }
}
