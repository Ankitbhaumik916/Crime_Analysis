import streamlit as st
import os
import importlib

st.set_page_config(page_title="Crime Pattern Database", layout="wide")

# Initialize session state for user
if 'user' not in st.session_state:
    st.session_state.user = 'admin'  # Default user for now

st.title("🚔 Crime Pattern Management System")

# --- Auto-detect all Python files in 'pages' folder ---
pages_dir = "pages"
page_files = [f for f in os.listdir(pages_dir) if f.endswith(".py") and not f.startswith("__")]

# Create a friendly name from filename
def format_page_name(filename):
    # Example: "1_Manage_Crimes.py" -> "Manage Crimes"
    name = filename.replace(".py", "")
    name = name.split("_", 1)[-1] if "_" in name else name
    return name.replace("_", " ").title()

# Dictionary mapping user-friendly names to modules
pages = {format_page_name(f): f.replace(".py", "") for f in page_files}

# Sidebar menu
selected_page = st.sidebar.selectbox("Choose a page", list(pages.keys()))

# Dynamically import and run the selected page
module_name = f"{pages_dir}.{pages[selected_page]}"
module = importlib.import_module(module_name)

if hasattr(module, "app"):
    module.app()
else:
    st.error(f"The page **{selected_page}** does not have an `app()` function.")
