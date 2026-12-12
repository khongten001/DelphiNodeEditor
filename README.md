**DelphiNodeEditor** — Powerful visual node graph editor component for Delphi FMX

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/HemulGM/DelphiNodeEditor)
![GitHub](https://img.shields.io/badge/IDE%20Version-Delphi%2012+-red)
![GitHub](https://img.shields.io/badge/Framework-FMX-green)

<img src="https://github.com/HemulGM/DelphiNodeEditor/blob/main/image/windows.png?raw=true" alt="DelphiNodeEditor Demo">

A full-featured, cross-platform node-based visual programming / dataflow editor component for Delphi (works on **Windows**, **Linux**, **Android** and **MacOS**).

Perfect for creating visual scripting tools, shader editors, game logic editors, automation tools, or any application that needs a node graph UI.

---

### ✨ Features

- **Modern node UI** with customizable header/body colors
- **Two pin types**: `Exec` (flow) and `Data` (values)
- **Rich inspector** — edit node properties, pins, values (float, int, string, boolean, bitmap, point, JSON)
- **Full undo/redo** system with command pattern
- **Save / Load** as JSON (compatible with custom nodes)
- **Snap to grid**, zoom, pan, frame all, fit to selection
- **Copy / Paste / Cut / Duplicate** nodes (with links)
- **Reroute nodes**, **Comment / Frame** nodes
- **Drag & drop** node creation from context menu or toolbar
- **Validation** system
- **Execute/Debug** system
- **Highly extensible** — easy to register your own node classes
- **Cross-platform** (Delphi, FMX)
- **Graphic nodes** (transforming, transition, distortion, composite)
- **Math nodes** (base, geometry)
- **Logic nodes** (comparers, logic math)
- **Flow nodes** (loops, sequences, switch)

---

### Graph topology

`TNodeGraph.TopologyPolicy` applies to link creation, reconnection, validation and loading.

- `Acyclic` (default) rejects cycles.
- `AllowCycles` allows cycles between distinct nodes.
- `AllowCyclesAndSelfLinks` also allows links from an output to an input of the same node.

Set the policy on `Editor.Graph` before opening a graph that needs it. The host
owns this setting and saved JSON contains the links. Changing the policy resets
undo/redo. A change that would invalidate existing links is rejected. Cyclic
graphs can be edited, but whole-graph execution requires an acyclic topology.

---

### JSON executable values

Register the runtime nodes with `RegisterJSONValueNodes(Graph.Registry)` from
`FMX.NodeEditor.Node.JSON` (the demo already registers them). These nodes are
also used when opening a JSON document as a graph. Imports create a JSON Value
source and typed readers connected to their parent, with minimum initial heights.

`JSON Value` stores JSON in its inspector value, or reads JSON text from a
connected input (for example, an HTTP response). Its `Value` output carries
validated JSON and supports multiple readers. Connect it to `JSON String Value`,
`JSON Number Value` (Double), `JSON Boolean Value`,
`JSON Object Value`, `JSON Array Value`, or `JSON Null Value`. Each reader has a configurable or
connected `XPath` input and a typed `Value` output. All nodes support Exec/Next
flow and evaluation through data dependencies.

The single-value XPath subset uses `/property/nested` and one-based array
indices: `/items[1]/name`, `/matrix[2][1]`, or `/[1]` for an array root.
An empty path, `/`, or `.` selects the root. Property names containing dots are
literal. A single JSON-quoted member selector, such as `/["a/b"]` or `/[""]`,
supports arbitrary property names. Predicates, wildcards and recursive descent
are unsupported. Object and array outputs carry serialized JSON and
can feed further readers. Missing paths, type mismatches and invalid JSON
produce execution errors instead of default values.
Changing JSON text preserves pin identities and existing links. Values and paths
are saved with the graph; runtime results belong to the execution context.

---
### Dynamic pins and JSON Fields

Add `JSON Fields` from the `JSON Values` category. Enter an object such as
`{"name":"Ada","active":true}` in its JSON property and click **Apply**.
Connect the new field outputs before running the graph. A JSON or text source
connected to the `JSON` input supplies runtime values for the configured pins.
Execution leaves the pin schema and wires in place.

`JSON Fields` exposes top-level keys. Strings, numbers and booleans have typed
outputs. Objects, arrays and null are carried as JSON text. Existing fields
keep their pin IDs. Removed fields lose their links, and type changes remove
only incompatible links. Undo restores the previous JSON, pin schema and links.
Applying invalid JSON or a non-object leaves the existing schema in place.

Custom nodes can call `TNodeExecutionContext.RequestDynamicPins` with a list of
`TDynamicPinSpec` records. The editor publishes requests after execution on the
UI thread. A host using a synchronous execution context calls
`ApplyDynamicPins` after evaluation, on the graph's owning thread. To change
the schema directly while the graph is idle, call `TNodeGraph.UpdateDynamicPins`.
Each request describes the complete managed pin set for one direction.
Static pins and manually added pins are outside that set.

---

### 📋 Requirements

- Delphi 12+
- No external dependencies (pure FMX)

---

### 🧪 Tested On (Delphi 13)

- **Windows 10/11** (32/64bits)
- **Linux** (WSL Ubuntu 22.04/24.04, GTK3)
- **Android** (Android 16, Skia)
- **MacOS** (Monterey)

---

### 📄 License

[MIT License.](https://github.com/HemulGM/DelphiNodeEditor/tree/main#MIT-1-ov-file)

---

### 🤝 Contributing

Contributions are welcome!

- Report bugs
- Add new example nodes
- Improve documentation
- Add more features (pin colors per type, sub-graphs, etc.)

---
