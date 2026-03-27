document.addEventListener("DOMContentLoaded", () => {
    const menuToggle = document.querySelector("[data-menu-toggle]");
    const navLinks = document.querySelector("[data-nav-links]");

    if (menuToggle && navLinks) {
        menuToggle.addEventListener("click", () => {
            navLinks.classList.toggle("open");
            menuToggle.setAttribute("aria-expanded", navLinks.classList.contains("open") ? "true" : "false");
        });
    }

    const carousel = document.querySelector("[data-home-carousel]");
    if (!carousel) {
        return;
    }

    const viewport = carousel.querySelector("[data-home-viewport]");
    const track = carousel.querySelector("[data-home-track]");
    const slides = Array.from(carousel.querySelectorAll("[data-home-slide]"));
    const slideImages = slides.map(slide => slide.querySelector("img")).filter(Boolean);
    const dots = Array.from(carousel.querySelectorAll("[data-home-dot]"));
    if (!viewport || !track || slides.length <= 1 || slides.length !== dots.length) {
        return;
    }

    const firstClone = slides[0].cloneNode(true);
    const lastClone = slides[slides.length - 1].cloneNode(true);
    firstClone.setAttribute("aria-hidden", "true");
    lastClone.setAttribute("aria-hidden", "true");
    firstClone.dataset.clone = "true";
    lastClone.dataset.clone = "true";
    track.insertBefore(lastClone, slides[0]);
    track.appendChild(firstClone);

    const slideCount = slides.length;
    let currentIndex = 1;
    let autoplayId = null;
    let slideWidth = 0;
    let pointerId = null;
    let startX = 0;
    let deltaX = 0;
    let isDragging = false;

    function updateSlideWidth() {
        slideWidth = viewport.getBoundingClientRect().width;
    }

    function getViewportHeightBounds() {
        if (window.innerWidth <= 520) {
            return { min: 220, max: 360 };
        }

        if (window.innerWidth <= 860) {
            return { min: 260, max: 420 };
        }

        return { min: 320, max: 520 };
    }

    function updateViewportHeight(index = getLogicalIndex()) {
        const currentSlide = slides[index];
        const image = currentSlide ? currentSlide.querySelector("img") : null;
        const imageRatio = image && image.naturalWidth > 0 && image.naturalHeight > 0
            ? image.naturalWidth / image.naturalHeight
            : 16 / 10;
        const bounds = getViewportHeightBounds();
        const calculatedHeight = Math.round(slideWidth / imageRatio);
        const nextHeight = Math.max(bounds.min, Math.min(bounds.max, calculatedHeight));
        viewport.style.setProperty("--home-gallery-height", `${nextHeight}px`);
    }

    function getLogicalIndex(index = currentIndex) {
        if (index === 0) {
            return slideCount - 1;
        }

        if (index === slideCount + 1) {
            return 0;
        }

        return index - 1;
    }

    function updateDots() {
        const logicalIndex = getLogicalIndex();
        dots.forEach((dot, index) => {
            const isActive = index === logicalIndex;
            dot.classList.toggle("is-active", isActive);
            dot.setAttribute("aria-pressed", isActive ? "true" : "false");
        });
    }

    function renderTrack(animate, dragOffset = 0) {
        track.style.transition = animate ? "transform 0.58s ease" : "none";
        track.style.transform = `translate3d(${(-currentIndex * slideWidth) + dragOffset}px, 0, 0)`;
    }

    function goToSlide(nextIndex, animate = true) {
        currentIndex = nextIndex;
        deltaX = 0;
        updateViewportHeight(getLogicalIndex(nextIndex));
        renderTrack(animate);
        updateDots();
    }

    function stopAutoplay() {
        if (autoplayId) {
            window.clearInterval(autoplayId);
            autoplayId = null;
        }
    }

    function startAutoplay() {
        stopAutoplay();
        autoplayId = window.setInterval(() => {
            goToSlide(currentIndex + 1);
        }, 3000);
    }

    function finishDrag(event) {
        if (pointerId === null || event.pointerId !== pointerId) {
            return;
        }

        viewport.releasePointerCapture(pointerId);
        viewport.classList.remove("is-dragging");

        const threshold = slideWidth * 0.16;
        const travel = deltaX;
        pointerId = null;

        if (travel <= -threshold) {
            goToSlide(currentIndex + 1);
        } else if (travel >= threshold) {
            goToSlide(currentIndex - 1);
        } else {
            goToSlide(currentIndex);
        }

        isDragging = false;
        startAutoplay();
    }

    dots.forEach((dot, index) => {
        dot.addEventListener("click", () => {
            goToSlide(index + 1);
            startAutoplay();
        });
    });

    viewport.addEventListener("pointerdown", (event) => {
        if (event.pointerType === "mouse" && event.button !== 0) {
            return;
        }

        stopAutoplay();
        updateSlideWidth();
        pointerId = event.pointerId;
        startX = event.clientX;
        deltaX = 0;
        isDragging = true;
        viewport.classList.add("is-dragging");
        viewport.setPointerCapture(pointerId);
        renderTrack(false);
    });

    viewport.addEventListener("pointermove", (event) => {
        if (!isDragging || pointerId === null || event.pointerId !== pointerId) {
            return;
        }

        deltaX = event.clientX - startX;
        renderTrack(false, deltaX);
    });

    viewport.addEventListener("pointerup", finishDrag);
    viewport.addEventListener("pointercancel", finishDrag);

    track.addEventListener("transitionend", () => {
        if (currentIndex === 0) {
            goToSlide(slideCount, false);
            return;
        }

        if (currentIndex === slideCount + 1) {
            goToSlide(1, false);
        }
    });

    track.addEventListener("dragstart", (event) => {
        event.preventDefault();
    });

    document.addEventListener("visibilitychange", () => {
        if (document.hidden) {
            stopAutoplay();
        } else {
            startAutoplay();
        }
    });

    window.addEventListener("resize", () => {
        updateSlideWidth();
        updateViewportHeight();
        renderTrack(false);
    });

    slideImages.forEach(image => {
        if (!image.complete) {
            image.addEventListener("load", () => {
                updateSlideWidth();
                updateViewportHeight();
                renderTrack(false);
            }, { once: true });
        }
    });

    updateSlideWidth();
    updateViewportHeight(0);
    goToSlide(1, false);
    startAutoplay();
});
