import "widgets";
import { ChartGPU, connectCharts } from "chartgpu";

// groupId -> { charts: Map(elementId -> Promise<ChartGPUInstance>), disconnect: function | null }
const groups = {};

function syncGroup(groupId, syncZoom) {
  const group = groups[groupId];
  Promise.allSettled([...group.charts.values()]).then((results) => {
    const instances = results
      .filter((r) => r.status === "fulfilled" && !r.value.disposed)
      .map((r) => r.value);
    // remove previous connection before connecting again (avoid duplicated listeners)
    if (group.disconnect) {
      group.disconnect();
      group.disconnect = null;
    }
    if (instances.length > 1) {
      group.disconnect = connectCharts(instances, { syncZoom: syncZoom });
    }
  });
}

function showError(el, err) {
  el.innerHTML = "";
  const msg = document.createElement("pre");
  msg.className = "chartgpu-error";
  msg.style.cssText =
    "margin:0;padding:1em;color:#b00020;white-space:pre-wrap;font-size:0.85em;";
  msg.textContent = err && err.message ? err.message : String(err);
  el.appendChild(msg);
}

// ChartGPU places a bottom legend and the zoom slider at the same place (bottom of the container):
// move the legend above the slider.
function placeLegend(el) {
  const children = Array.from(el.children);
  const legend = children.find((c) => c.style.zIndex === "15" && c.style.bottom !== "");
  if (!legend) return;
  const slider = children.find(
    (c) =>
      c !== legend &&
      c.tagName === "DIV" &&
      c.style.bottom === "0px" &&
      c.style.left === "0px" &&
      c.style.right === "0px" &&
      c.style.top === ""
  );
  legend.style.bottom = slider ? `${slider.offsetHeight + 8}px` : "8px";
}

HTMLWidgets.widget({
  name: "chartgpu",
  type: "output",
  factory: function (el, width, height) {
    let chart = null;
    let groupId = null;

    return {
      renderValue: function (x) {
        const options = x.options;

        if (chart === null) {
          chart = ChartGPU.create(el, options);
          chart.then(() => placeLegend(el), () => {});
          chart.catch((err) => {
            console.error(err);
            showError(el, err);
            chart = null;
          });
        } else {
          chart.then((instance) => {
            instance.setOption(options);
            placeLegend(el);
          });
        }

        // group may have changed between two renders (e.g. in Shiny)
        const newGroupId = x.syncGroup || null;
        if (groupId && groupId !== newGroupId && groups[groupId]) {
          groups[groupId].charts.delete(el.id);
          syncGroup(groupId, false);
        }
        groupId = newGroupId;
        if (groupId && chart !== null) {
          if (!groups[groupId]) {
            groups[groupId] = { charts: new Map(), disconnect: null };
          }
          groups[groupId].charts.set(el.id, chart);
          syncGroup(groupId, !!x.syncZoom);
        }
      },

      resize: function (width, height) {
        if (chart) {
          chart.then((instance) => {
            instance.resize();
            placeLegend(el);
          });
        }
      },

      getChart: function () {
        return chart;
      }
    };
  }
});
