// Animate progress bars in on load (width set via inline style, transitioned in CSS)
document.addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('.bar-fill').forEach(el => {
        const target = el.style.width;
        el.style.width = '0%';
        requestAnimationFrame(() => requestAnimationFrame(() => { el.style.width = target; }));
    });
});
