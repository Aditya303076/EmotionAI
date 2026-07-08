import pandas as pd
import numpy as np
from pathlib import Path

def main():
    print("Generating synthetic FER2013 dataset...")
    # Set seed for reproducibility
    np.random.seed(42)
    
    classes = [0, 1, 2, 3, 4, 5, 6]
    usages = ["Training", "PublicTest", "PrivateTest"]
    rows_per_combo = 20 # 20 rows * 7 classes * 3 usages = 420 rows
    
    emotions = []
    pixel_strings = []
    usage_list = []
    
    for emotion in classes:
        for usage in usages:
            for _ in range(rows_per_combo):
                # Generate 48x48 random pixel values from 0 to 255
                pixels = np.random.randint(0, 256, size=(48 * 48,))
                pixel_str = " ".join(map(str, pixels))
                
                emotions.append(emotion)
                pixel_strings.append(pixel_str)
                usage_list.append(usage)
                
    df = pd.DataFrame({
        "emotion": emotions,
        "pixels": pixel_strings,
        "Usage": usage_list
    })
    
    output_dir = Path("dataset/raw")
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / "fer2013.csv"
    df.to_csv(output_path, index=False)
    print(f"Generated synthetic FER2013 dataset with {len(df)} rows at {output_path}")

if __name__ == "__main__":
    main()
