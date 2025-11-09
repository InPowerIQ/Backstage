
function ZoomImages(sender) {

    var originalImage = document.getElementById('imgOriginal');
    var modWidth = originalImage.width + 100;
    var modheight = originalImage.height + 100;
    window.resizeTo((modWidth + 100), (modheight + 100));
    originalImage.style.width = "100%";
    originalImage.style.height = "90%";

}

function ZoomOutImages(sender) {
    var originalImage = document.getElementById('imgOriginal');
    var modWidth = originalImage.width - 130;
    var modheight = originalImage.height - 20;
   
    if (modWidth >= 1200 && modWidth <= 1400) {
        window.resizeTo((1100), (950));
        originalImage.style.width = "100%";
        originalImage.style.height = "90%";
        return false;
    }

    if (modheight < 400) {
        modheight = 400;
        modWidth = 600;
    }
    window.resizeTo((modWidth + 100), (modheight + 100));
    originalImage.style.width = "100%";
    originalImage.style.height = "90%";

}