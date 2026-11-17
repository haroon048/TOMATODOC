import numpy as np
from PIL import Image


MESSAGES = {
    "en": "No tomato leaf detected. Please upload a clear photo of a tomato plant leaf.",
    "ur": "اس تصویر میں ٹماٹر کا پتا نہیں ملا۔ برائے مہربانی ٹماٹر کے پتے کی واضح تصویر اپلوڈ کریں۔",
    "ur_roman": "Is tasweer mein tamatar ka patta nahi mila. Barah-e-karam tamatar ke pattay ki saaf tasweer upload karein.",
    "sd": "هن تصوير ۾ ٽماٽي جو پن نه مليو. مهرباني ڪري ٽماٽي جي پن جي صاف تصوير اپلوڊ ڪريو.",
    "ps": "په دې انځور کې د روميانو پاڼه ونه موندل شوه. مهرباني وکړئ د روميانو د پاڼې روښانه انځور اپلوډ کړئ.",
    "pa": "ایس تصویر وچ ٹماٹر دا پتا نہیں لبھیا۔ مہربانی کر کے ٹماٹر دے پتے دی صاف تصویر لاؤ۔",
}


def validate_tomato_leaf(image_path: str, lang: str = "en") -> tuple[bool, str]:
    """
    Validates whether an uploaded image contains genuine tomato leaf or plant foliage.
    Rejects non-leaf images, diagrams, computer UI screenshots, text documents,
    synthetic graphics, faces, animals, and random objects.
    
    Returns (is_valid, error_message).
    """
    lang_code = lang.lower().strip()
    if lang_code not in MESSAGES:
        lang_code = "en"
    reject_msg = MESSAGES[lang_code]

    try:
        with Image.open(image_path) as raw_img:
            img = raw_img.convert("RGB")
            
            # Minimum dimension check
            if img.width < 40 or img.height < 40:
                return False, reject_msg

            # Downscale to 224x224 for fast and uniform optical analysis
            thumb = img.resize((224, 224), Image.Resampling.BILINEAR)
            arr = np.array(thumb).astype("float32") / 255.0

        r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]

        # 1. Check for blank / solid / uninformative images
        std_rgb = float(np.std(arr))
        if std_rgb < 0.04:
            return False, reject_msg

        # 2. Plant Chlorophyll & Foliage Detection
        # Excess Green Index (ExG = 2*G - R - B) - Agronomic vegetation standard
        exg = 2 * g - r - b
        green_mask = (exg > 0.03) & (g > b) & (g > 0.10)

        # Chlorotic (yellowing) / Necrotic (brown lesions / blight / spots) leaf tissue
        yellow_brown_mask = (
            (r > b + 0.06) & 
            (g > b + 0.02) & 
            (r > 0.15) & 
            (g > 0.12) & 
            (abs(r - g) < 0.28) & 
            (~green_mask)
        )

        foliage_mask = green_mask | yellow_brown_mask
        foliage_ratio = float(np.mean(foliage_mask))

        # 3. Unnatural / Synthetic Non-Plant Color Detection
        # Saturated blues, cyans, violets, magentas (non-existent in natural tomato leaves)
        unnatural_blue = (b > g + 0.08) & (b > r + 0.05) & (b > 0.20)
        unnatural_magenta = (r > 0.40) & (b > 0.40) & (g < 0.30)
        unnatural_mask = unnatural_blue | unnatural_magenta
        unnatural_ratio = float(np.mean(unnatural_mask))

        # 4. Synthetic Graphic / UI Screenshot Flatness Check
        gray = 0.299 * r + 0.587 * g + 0.114 * b
        diff_x = np.abs(gray[:-1, 1:] - gray[:-1, :-1])
        diff_y = np.abs(gray[1:, :-1] - gray[:-1, :-1])
        flat_pixels = (diff_x < 0.005) & (diff_y < 0.005)
        flat_ratio = float(np.mean(flat_pixels))

        # Diagnostic checks:
        # A. Heavy unnatural non-plant colors (diagrams, UI, cars, clothes, rooms)
        if unnatural_ratio > 0.15:
            return False, reject_msg

        # B. Not enough plant/leaf tissue detected in the image
        if foliage_ratio < 0.18:
            return False, reject_msg

        # C. Flat digital graphics / UI diagrams with low foliage
        if flat_ratio > 0.40 and foliage_ratio < 0.35:
            return False, reject_msg

        return True, ""

    except Exception:
        # In case of file read error
        return False, reject_msg

