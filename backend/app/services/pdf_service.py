
import pymupdf
import pytesseract
from PIL import Image
import io


def extract_text_from_pdf(file_content: bytes):
    """
    Extract text from a PDF file page by page.
    """

    extracted_pages = []

    # pymupdf open PDF from its binary content
    # PyMuPDF opens the PDF directly from memory. no need to store on disk
    with pymupdf.open(
        stream=file_content,
        filetype="pdf"
    ) as pdf_document:

        # Iterate through every page
        for page_number, page in enumerate(pdf_document, start=1):

            # Extract text from the current page
            page_text = page.get_text("text", sort=True)
            # If the page has no embedded text, use OCR
            if not page_text.strip():
                pix = page.get_pixmap(dpi=200)

                image_bytes = pix.tobytes("png")
                image = Image.open(io.BytesIO(image_bytes))

                page_text = pytesseract.image_to_string(
                    image,
                    lang="eng"
                )

            print(
                    f"Page {page_number}: "
                    f"{len(page_text)} characters extracted")
                        

            if page_text.strip():
                print("Preview:", page_text[:150])

            extracted_pages.append({
                "page_number": page_number,
                "text": page_text
            })

    return extracted_pages
