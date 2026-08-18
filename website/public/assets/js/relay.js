// SPDX-FileCopyrightText: © 2026 Outis Labs
// SPDX-License-Identifier: MIT
// The beacon relay from Aeschylus, Agamemnon 281-316. Stations light in sequence,
// west from Troy to Argos. No dependencies, no tracking, degrades to fully lit.

(function () {
  var STATIONS = [
    { name: "IDA",          x: 60,  y: 74 },
    { name: "LEMNOS",       x: 170, y: 62 },
    { name: "ATHOS",        x: 300, y: 58 },
    { name: "MAKISTOS",     x: 420, y: 66 },
    { name: "MESSAPION",    x: 540, y: 70 },
    { name: "KITHAIRON",    x: 610, y: 88 },
    { name: "AIGIPLANKTOS", x: 670, y: 64 },
    { name: "ARACHNAION",   x: 790, y: 72 },
    { name: "ARGOS",        x: 850, y: 88 }
  ];

  var NS = "http://www.w3.org/2000/svg";
  var host = document.getElementById("beacons");
  if (!host) return;

  var reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  STATIONS.forEach(function (s, i) {
    var g = document.createElementNS(NS, "g");
    g.setAttribute("class", "beacon");

    var flame = document.createElementNS(NS, "path");
    flame.setAttribute("class", "beacon-flame");
    flame.setAttribute("d", "M" + s.x + " " + (s.y - 16) +
      " q 5 7 0 12 q -5 -5 0 -12 z");
    flame.setAttribute("fill", "var(--signal)");

    var post = document.createElementNS(NS, "rect");
    post.setAttribute("x", s.x - 1.5);
    post.setAttribute("y", s.y - 4);
    post.setAttribute("width", 3);
    post.setAttribute("height", 6);
    post.setAttribute("fill", "var(--edge)");

    var label = document.createElementNS(NS, "text");
    label.setAttribute("class", "beacon-label");
    label.setAttribute("x", s.x);
    label.setAttribute("y", s.y + 16);
    label.setAttribute("text-anchor", "middle");
    label.textContent = s.name;

    g.appendChild(post);
    g.appendChild(flame);
    g.appendChild(label);
    host.appendChild(g);

    if (reduced) {
      g.classList.add("beacon-lit");
    } else {
      window.setTimeout(function () { g.classList.add("beacon-lit"); }, 400 + i * 260);
    }
  });
})();
