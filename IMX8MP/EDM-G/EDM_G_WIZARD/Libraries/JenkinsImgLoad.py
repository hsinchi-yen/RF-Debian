# pip install requests tqdm selenium

# v1.2 2025/08/29 
# added condition if no found md5 file element then reported error
# added md5 check function ("get_md5sum_and_log")

# v1.3 2025/09/01
# added if no md5 file then not doing decompress action 
# remove rename process for considering multiple scenarios 
# added dynamic finding bz2/bmap files for robot framework call function

import requests
import os
import logging
import time
import bz2
import subprocess
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException
from urllib.parse import urlparse
from tqdm import tqdm
from selenium.webdriver.chrome.service import Service   #needed if use hardedcode path 

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

class JenkinsImgLoad:
    
    @staticmethod
    def create_chrome_driver(download_dir, headless=True):
        """
        Create and configure a Selenium Chrome WebDriver for automated downloads.

        Args:
            download_dir (str): Directory where files will be downloaded.
            headless (bool): Whether to run Chrome in headless mode.

        Returns:
            selenium.webdriver.Chrome: Configured Chrome WebDriver instance.
        """
        # Ensure the download directory exists
        os.makedirs(download_dir, exist_ok=True)

        # Set up Chrome options
        chrome_options = Options()
        if headless:
            # Run Chrome in headless mode (no GUI)
            chrome_options.add_argument("--headless=new")
        # Set Chrome preferences for automatic downloads
        chrome_options.add_experimental_option("prefs", {
            "download.prompt_for_download": False,  # Don't prompt for download
            "download.default_directory": os.path.abspath(download_dir),  # Set default download dir
            "directory_upgrade": True,  # Allow directory upgrades
            "safebrowsing.enabled": True  # Enable safe browsing
        })
        # Additional options for running in containers or CI environments
        chrome_options.add_argument("--no-sandbox")
        chrome_options.add_argument("--disable-dev-shm-usage")

        # Hardcoded chromedriver path
        chromedriver_path = "/usr/local/bin/chromedriver"
        if os.path.exists(chromedriver_path):
            # Use hardcoded path if exists
            logger.info(f"ℹ️ chromedriver path found :{chromedriver_path}")
            service = Service(chromedriver_path)
            # Use the Service object to specify chromedriver path
            return webdriver.Chrome(service=service, options=chrome_options)
        else:
            # Use Selenium Manager (default behavior),needs internet environment
            logger.info("ℹ️ chromedriver path not found, used Selenium manager instead")
            return webdriver.Chrome(options=chrome_options)
    
    @staticmethod
    def download_file_with_cookies(driver, url, download_dir):
        """
        Download a file from a URL using cookies from a Selenium WebDriver session.
        Shows a progress bar and logs download info.
        Args:
            driver: Selenium WebDriver instance (already logged in).
            url: The file URL to download.
            download_dir: Directory to save the downloaded file.
        Returns:
            Tuple of (save_path, total_size)
        """
        # Ensure the download directory exists
        os.makedirs(download_dir, exist_ok=True)
        # Extract the filename from the URL
        filename = os.path.basename(urlparse(url).path)
        save_path = os.path.join(download_dir, filename)

        # Remove the file if it already exists to avoid partial/old files
        if os.path.exists(save_path):
            os.remove(save_path)

        # Get cookies from the Selenium driver and format for requests
        cookies = {c['name']: c['value'] for c in driver.get_cookies()}
        # Set a user-agent header for the request
        headers = {"User-Agent": "Mozilla/5.0"}

        # Start the download with cookies and headers, streaming the response
        with requests.get(url, cookies=cookies, headers=headers, stream=True) as r:
            r.raise_for_status()  # Raise an error for bad status
            total_size = int(r.headers.get('Content-Length', 0))  # Get total file size
            start = time.time()  # Start timing

            # Open the file for writing in binary mode and set up a tqdm progress bar
            with open(save_path, 'wb') as f, tqdm(
                desc=f"⬇️  Downloading {filename}",
                total=total_size,
                unit='B',
                unit_scale=True,
                unit_divisor=1024,
            ) as bar:
                # Download the file in chunks and update the progress bar
                for chunk in r.iter_content(chunk_size=8192):
                    if chunk:
                        f.write(chunk)
                        bar.update(len(chunk))

            end = time.time()  # End timing
            # Log download completion, time taken, and file size
            logger.info(f"✅ Download complete: {save_path}")
            logger.info(f"   Time taken       : {end - start:.2f} seconds")
            logger.info(f"   File size        : {total_size} bytes")

        # Return the path and size of the downloaded file
        return save_path, total_size
    
    @staticmethod 
    def decompress_bz2_to_wic(bz2_path: str, output_dir: str) -> str:
        wic_filename = os.path.basename(bz2_path).replace(".bz2", "")
        wic_path = os.path.join(output_dir, wic_filename)
        with bz2.BZ2File(bz2_path, 'rb') as bz2_file, open(wic_path, 'wb') as wic_file:
            
            for data in iter(lambda: bz2_file.read(1024 * 1024), b''):
                wic_file.write(data)
        logger.info(f"✅ Decompression complete: {wic_path}")
        return wic_path
    
    # @staticmethod           
    # def append_md5sum_to_log(md5_path, log_path):
    #     with open(md5_path, "r") as md5f, open(log_path, "a") as logf:
    #         logf.write("\n=== Contents of MD5SUM File ===\n")
    #         for line in md5f:
    #             logf.write(line)
                
    @staticmethod
    def get_md5sum_and_log(wic_path, md5_path, log_path, download_dir):
        
        with open(log_path, "a") as logf:
            logf.write("\n=== Contents of MD5SUM File ===\n")
            with open(md5_path, "r") as md5f:
                for line in md5f:
                    logf.write(line)

            logf.write("\n=== MD5 Verification Result ===\n")

            try:
                # call Linux md5sum -c
                result = subprocess.run(
                    ["md5sum", "-c", os.path.basename(md5_path)],
                    cwd=download_dir,
                    text=True,
                    capture_output=True,
                    check=False   # no raise exception
                )
              
                #print(result)
                if result.returncode == 0:
                    logger.info(f"✅ md5sum verification ok")
                    logf.write(f"md5sum verified {result.stdout} \n")
                else:
                    logger.info("❌ md5sum verification failed")
                    logf.write("md5sum verification failed \n")
                    logf.write(result.stdout)
                    logf.write(result.stderr)

            except Exception as e:
                logger.info(f"⚠️ Error running md5sum: {e}")
                logf.write(f"Error running md5sum: {e}\n")
                
        os.remove(wic_path)
        print(f"Removed decompressed file: {wic_path}")
        
   
       
    @staticmethod
    def write_download_log(download_dir, artifact_link, build_id, os_version_classifier, bz2_info, bmap_info):
        log_path = os.path.join(download_dir, "Image.log")
        with open(log_path, "w") as f:
            f.write("=== Jenkins Artifact Download Summary ===\n")
            f.write(f"{'Jenkins Build ID':20} : {build_id}\n")
            f.write(f"{'OS Classifier':20} : {os_version_classifier}\n")
            f.write(f"{'Artifact Link':20} : {artifact_link}\n")
            f.write("\n--- Files ---\n")
            for label, info in [("BZ2", bz2_info), ("BMAP", bmap_info)]:
                f.write(f"{label + ' File':20} : {info['filename']}\n")
                f.write(f"{'Size':20} : {info['size']} bytes\n")
        return log_path

    @staticmethod
    def write_html_table(download_dir, artifact_link, build_id, os_version_classifier, bz2_info, bmap_info):
        html_path = os.path.join(download_dir, "Image_Report.html")
        with open(html_path, "w") as f:
            f.write("<html><head><title>Jenkins Artifact Download Report</title></head><body>\n")
            f.write("<h2>Jenkins Artifact Download Summary</h2>\n")

            # Build Info Section
            f.write("<table border='1' cellpadding='5' cellspacing='0' style='margin-bottom: 20px;'>\n")
            f.write("<tr><th colspan='2'>Build Info</th></tr>\n")
            f.write(f"<tr><td>Download Directory</td><td>{download_dir}</td></tr>\n")
            f.write(f"<tr><td>Jenkins Build ID</td><td>{build_id}</td></tr>\n")
            f.write(f"<tr><td>OS Version Classifier</td><td>{os_version_classifier}</td></tr>\n")
            f.write(f"<tr><td>Artifact Link</td><td><a href='{artifact_link}'>{artifact_link}</a></td></tr>\n")
            f.write("</table>\n")

            # File Info Section
            f.write("<table border='1' cellpadding='5' cellspacing='0'>\n")
            f.write("<tr><th>File</th><th>Size (bytes)</th></tr>\n")
            for info in [bz2_info, bmap_info]:
                f.write(f"<tr><td>{info['filename']}</td><td>{info['size']}</td></tr>\n")
            f.write("</table>\n")

            f.write("</body></html>\n")
        return html_path
            
    @classmethod
    def get_jenkins_artifacts(cls,jenkins_url, username, password, platform, base=None, headless=True, download_dir="./Images"):
        driver = cls.create_chrome_driver(download_dir, headless)
        #wait = WebDriverWait(driver, 20)
        wait = WebDriverWait(driver, 5)
        try:
            logger.info(f"Opening Jenkins URL: {jenkins_url}")
            driver.get(jenkins_url)
        
            wait.until(EC.visibility_of_element_located((By.ID, "j_username"))).send_keys(username)
            driver.find_element(By.NAME, "j_password").send_keys(password)
            driver.find_element(By.NAME, "Submit").click()
            wait.until(EC.presence_of_element_located((By.XPATH, "//a[contains(@href, 'logout')]")))
            logger.info("✅ Login successful")

            parts = jenkins_url.rstrip('/').split('/')
            build_id = parts[-2] if parts[-1] == '' else parts[-1]
            classifier_path = parts[-3] if parts[-1] == '' else parts[-2]
            os_version_classifier = f"{classifier_path}/builds"
            logger.info(f"Jenkins Build ID: {build_id}")
            logger.info(f"OS Classifier: {os_version_classifier}")

            wait.until(EC.element_to_be_clickable((By.XPATH, "//a[text()='Build Artifacts']"))).click()

            if platform == "edm-imx6" and base:
                xpath = f"//a[text()='{platform}' and contains(@href, '{base}')]"
            else:
                xpath = f"//a[text()='{platform}']"
                
            
            platform_elem = wait.until(EC.presence_of_element_located((By.XPATH, xpath)))
            artifact_link = platform_elem.get_attribute("href")
            logger.info(f"Artifact link: {artifact_link}")
            driver.get(artifact_link)

            # Get download link
            #============= Added condition if not found md5sum element 
            try:
                md5_elem = wait.until(EC.presence_of_element_located((By.XPATH, "//a[contains(@href, '.md5sum')]")))
                md5_href = md5_elem.get_attribute("href")
                md5_path, _ = cls.download_file_with_cookies(driver, md5_href, download_dir)
                
            except TimeoutException:
                logger.info("🟡 Not found md5sum element")
                md5_path = None
            #============= Added condition if not found md5sum element
            
            #md5_href = wait.until(EC.presence_of_element_located((By.XPATH, "//a[contains(@href, '.md5sum')]"))).get_attribute("href")
            bz2_href = wait.until(EC.presence_of_element_located((By.XPATH, "//a[contains(@href, '.bz2')]"))).get_attribute("href")
            bmap_href = wait.until(EC.presence_of_element_located((By.XPATH, "//a[contains(@href, '.bmap')]"))).get_attribute("href")
            
            # Download Files : md5sum/bz2/bmap
            #md5_path, _ = cls.download_file_with_cookies(driver, md5_href, download_dir)
            bz2_path, bz2_size = cls.download_file_with_cookies(driver, bz2_href, download_dir)
            bmap_path, bmap_size = cls.download_file_with_cookies(driver, bmap_href, download_dir)

            logger.info("✅ All files downloaded and information collected.")
            
            # Decompress bz2 file 
            if md5_path :
                logger.info("⌛ Decompressing bz2 file.....")
                wic_path = cls.decompress_bz2_to_wic(bz2_path, download_dir)
                wic_filename = os.path.basename(wic_path)
            
            
            bz2_info = {
                'filename': os.path.basename(bz2_path),
                'size'    : bz2_size,
            }
            bmap_info = {
                'filename': os.path.basename(bmap_path),
                'size'    : bmap_size,
            }
            
            log_path = cls.write_download_log(download_dir, artifact_link, build_id, os_version_classifier, bz2_info, bmap_info)
            cls.write_html_table(download_dir, artifact_link, build_id, os_version_classifier, bz2_info, bmap_info)
            
            if md5_path : 
                cls.get_md5sum_and_log(wic_path, md5_path, log_path, download_dir)
            #cls.rename_artifacts_and_log(download_dir, bz2_info, bmap_info, log_path)
           
            return {
                'artifact_link': artifact_link,
                'build_id': build_id,
                'os_version_classifier': os_version_classifier,
                'bz2': bz2_info,
                'bmap': bmap_info,
                'success': True
            }

        except TimeoutException:
            logger.error("❌ Timeout while waiting for element.")
            return {'success': False, 'error': 'Timeout'}
        except Exception as e:
            logger.error(f"❌ Error: {str(e)}")
            return {'success': False, 'error': str(e)}
        finally:
            driver.quit()

    @classmethod
    def Load_jenkins_Image(cls, jenkins_url, username, password, platform, base=None, headless=True, download_dir="./Images"):
        return cls.get_jenkins_artifacts(jenkins_url, username, password, platform, base, headless, download_dir)
    

    #Independent Fucntion for bz2 and bmap file finding
    @staticmethod
    def Find_bz2_and_bmap(download_dir):
        bz2_file = None
        bmap_file = None
        try:
            for f in os.listdir(download_dir):
                if f.endswith('.bz2') and bz2_file is None:
                    bz2_file = f
                elif f.endswith('.bmap') and bmap_file is None:
                    bmap_file = f
                if bz2_file and bmap_file:
                    break

            return bz2_file, bmap_file
        except (FileNotFoundError, NotADirectoryError, PermissionError) as e:
            print(f"Error while searching files in {download_dir}: {e}")
            return None, None
