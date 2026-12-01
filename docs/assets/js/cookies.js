document.addEventListener("DOMContentLoaded", function () {
    const banner = document.getElementById("cookie-banner");
    const btnAccept = document.getElementById("cookie-accept");
    const btnReject = document.getElementById("cookie-reject");
    const btnReset = document.getElementById("reset-cookie-preference");

    const consent = localStorage.getItem("usb2shellcookie");

    function loadAnalytics() {
        if (window.gaLoaded) return;
        window.gaLoaded = true;


        window.dataLayer = window.dataLayer || [];
        function gtag() { dataLayer.push(arguments); }
        window.gtag = gtag;
        
        gtag('js', new Date());
        gtag('config', 'G-T6HZ5R3ENV');

        const scriptGtag = document.createElement("script");
        scriptGtag.async = true;
        scriptGtag.src = "https://www.googletagmanager.com/gtag/js?id=G-T6HZ5R3ENV";
        document.head.appendChild(scriptGtag);
    }

    if (!consent) {
        if (banner) banner.style.display = "block";
    } else if (consent === "accepted") {
        loadAnalytics();
    }

    if (btnAccept) {
        btnAccept.addEventListener("click", function () {
            localStorage.setItem("usb2shellcookie", "accepted");
            if (banner) banner.style.display = "none";
            loadAnalytics();
        });
    }

    if (btnReject) {
        btnReject.addEventListener("click", function () {
            localStorage.setItem("usb2shellcookie", "rejected");
            if (banner) banner.style.display = "none";
        });
    }
});