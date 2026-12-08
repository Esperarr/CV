(() => {
    const carousels = document.querySelectorAll("[data-photo-carousel]");

    carousels.forEach((carousel) => {
        if (carousel.dataset.carouselReady === "true") {
            return;
        }

        const viewport = carousel.querySelector("[data-carousel-viewport]");
        const slides = Array.from(carousel.querySelectorAll("[data-carousel-slide]"));
        const dots = Array.from(carousel.querySelectorAll("[data-carousel-dot]"));
        const previousButton = carousel.querySelector("[data-carousel-previous]");
        const nextButton = carousel.querySelector("[data-carousel-next]");
        const status = carousel.querySelector("[data-carousel-status]");

        if (!viewport || slides.length === 0) {
            return;
        }

        let currentIndex = Math.max(
            0,
            slides.findIndex((slide) => slide.classList.contains("is-active"))
        );
        let drag = null;

        const showSlide = (requestedIndex, announce = true) => {
            currentIndex = (requestedIndex + slides.length) % slides.length;

            slides.forEach((slide, slideIndex) => {
                const isActive = slideIndex === currentIndex;
                slide.classList.toggle("is-active", isActive);
                slide.setAttribute("aria-hidden", String(!isActive));
            });

            dots.forEach((dot, dotIndex) => {
                const isActive = dotIndex === currentIndex;
                dot.classList.toggle("is-active", isActive);
                dot.setAttribute("aria-pressed", String(isActive));
            });

            if (status && announce) {
                status.textContent =
                    slides[currentIndex].getAttribute("aria-label") ||
                    `Photo ${currentIndex + 1} of ${slides.length}`;
            }
        };

        const clearDragStyles = () => {
            const activeSlide = slides[currentIndex];
            activeSlide.style.removeProperty("opacity");
            activeSlide.style.removeProperty("transform");
        };

        previousButton?.addEventListener("click", () => showSlide(currentIndex - 1));
        nextButton?.addEventListener("click", () => showSlide(currentIndex + 1));

        dots.forEach((dot, dotIndex) => {
            dot.addEventListener("click", () => showSlide(dotIndex));
        });

        carousel.addEventListener("keydown", (event) => {
            if (event.key === "ArrowLeft") {
                event.preventDefault();
                showSlide(currentIndex - 1);
            } else if (event.key === "ArrowRight") {
                event.preventDefault();
                showSlide(currentIndex + 1);
            } else if (event.key === "Home") {
                event.preventDefault();
                showSlide(0);
            } else if (event.key === "End") {
                event.preventDefault();
                showSlide(slides.length - 1);
            }
        });

        viewport.addEventListener("pointerdown", (event) => {
            if (event.pointerType === "mouse" && event.button !== 0) {
                return;
            }

            drag = {
                pointerId: event.pointerId,
                startX: event.clientX,
                startY: event.clientY,
                offsetX: 0,
                moved: false
            };

            viewport.setPointerCapture?.(event.pointerId);
        });

        viewport.addEventListener("pointermove", (event) => {
            if (!drag || drag.pointerId !== event.pointerId) {
                return;
            }

            drag.offsetX = event.clientX - drag.startX;
            const offsetY = event.clientY - drag.startY;

            if (!drag.moved && Math.abs(drag.offsetX) > 8 &&
                Math.abs(drag.offsetX) > Math.abs(offsetY)) {
                drag.moved = true;
                viewport.classList.add("is-dragging");
            }

            if (!drag.moved) {
                return;
            }

            event.preventDefault();
            const activeSlide = slides[currentIndex];
            const dragOpacity = Math.max(
                0.55,
                1 - Math.abs(drag.offsetX) / Math.max(viewport.clientWidth, 1)
            );
            activeSlide.style.transform = `translateX(${drag.offsetX}px)`;
            activeSlide.style.opacity = String(dragOpacity);
        });

        const endDrag = (event) => {
            if (!drag || drag.pointerId !== event.pointerId) {
                return;
            }

            const completedDrag = drag;
            drag = null;
            viewport.classList.remove("is-dragging");
            clearDragStyles();

            if (viewport.hasPointerCapture?.(completedDrag.pointerId)) {
                viewport.releasePointerCapture(completedDrag.pointerId);
            }

            const swipeThreshold = Math.min(70, viewport.clientWidth * 0.12);
            if (completedDrag.moved && Math.abs(completedDrag.offsetX) >= swipeThreshold) {
                showSlide(currentIndex + (completedDrag.offsetX < 0 ? 1 : -1));
            }
        };

        viewport.addEventListener("pointerup", endDrag);
        viewport.addEventListener("pointercancel", endDrag);

        showSlide(currentIndex, false);
        carousel.dataset.carouselReady = "true";
    });
})();
