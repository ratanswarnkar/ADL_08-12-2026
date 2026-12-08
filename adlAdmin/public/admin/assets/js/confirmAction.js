document.addEventListener("click", async function (e) {
  const btn = e.target.closest("[data-confirm]");
  if (!btn) return;

  const {
    title = "Are you sure?",
    text = "Do you want to continue?",
    icon = "warning",
    url,
    successText = "Updated successfully",
    toggleKey,
    toggleClassOn,
    toggleClassOff,
    toggleTextOn,
    toggleTextOff
  } = btn.dataset;

  if (!url || !toggleKey || !btn.dataset.id) {
    console.error("confirmAction: missing required data attributes");
    return;
  }

  const currentValue = btn.dataset.toggleValue;
  const nextValue = currentValue === "1" ? "0" : "1";

  const payload = {
    id: Number(btn.dataset.id),
    [toggleKey]: Number(nextValue)   // ✅ EXACT KEY SENT
  };

  const result = await Swal.fire({
    title,
    text,
    icon,
    showCancelButton: true,
    confirmButtonText: "Yes",
    cancelButtonText: "Cancel"
  });

  if (!result.isConfirmed) return;

  btn.disabled = true;

  try {
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload)
    });

    const data = await res.json();

    if (!data.success) {
      Swal.fire("Error", data.message || "Update failed", "error");
      return;
    }

    /* ===== UPDATE UI STATE ===== */
    btn.dataset.toggleValue = nextValue;

    if (toggleClassOn && toggleClassOff) {
      btn.classList.toggle(toggleClassOn, nextValue === "1");
      btn.classList.toggle(toggleClassOff, nextValue === "0");
    }

    if (toggleTextOn && toggleTextOff) {
      btn.textContent =
        nextValue === "1" ? toggleTextOn : toggleTextOff;
    }

    Swal.fire("Success", successText, "success");

  } catch (err) {
    console.error(err);
    Swal.fire("Error", "Something went wrong", "error");
  } finally {
    btn.disabled = false;
  }
});
