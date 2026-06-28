# PriceAid

PriceAid is an iOS application designed to help users monitor their grocery expenses by scanning supermarket receipts, extracting purchase information automatically and generating useful statistics about products, receipts and stores.

The project was developed as part of the **Swift App Development Bootcamp** at the University of Salerno.

## Overview

Managing daily expenses can be difficult when receipts are stored only on paper and product prices vary across supermarkets. PriceAid addresses this problem by allowing users to scan a receipt, automatically extract the most relevant information and organize the collected data in a structured way.

The application supports:

- receipt scanning from camera or photo gallery;
- automatic receipt detection and image cropping;
- OCR-based text recognition;
- extraction of receipt details, purchased products, quantities and prices;
- manual correction of extracted data;
- storage of receipts and products;
- product and receipt browsing;
- statistics and charts for expense analysis.

## Main Features

### Receipt Scanning

Users can select a supermarket and then scan a receipt either by taking a photo or by choosing an image from the gallery.

The application uses Apple Vision to detect the receipt area, crop the image and recognize the text contained in it.

### Automatic Information Extraction

The recognition module extracts relevant information from the receipt, including:

- supermarket details;
- store address;
- receipt number;
- receipt date;
- purchased products;
- product quantities;
- product prices;
- discounts and multi-quantity rows, where supported.

After extraction, users can review the detected information and manually correct possible OCR or parsing errors before confirming the receipt.

### Saved Data Management

Confirmed receipts and products are stored locally and can be viewed later. Users can inspect, edit or delete saved receipts and products.

The application also supports searching, filtering and ordering data to make navigation easier.

### Statistics

PriceAid provides visual statistics to help users better understand their expenses, including:

- total amount spent;
- number of saved receipts;
- average expense per receipt;
- number of purchased products;
- weekly spending trend;
- spending distribution by supermarket;
- product price trend over time.

## Personal Contribution

My main contribution to the project was the development of the automatic recognition module, implemented in `ScansionaManager`.

This module is responsible for:

- detecting the receipt inside the image;
- applying perspective correction and image cropping;
- normalizing image orientation;
- performing OCR through Apple Vision;
- grouping recognized text into rows;
- parsing receipt information;
- identifying products, prices, quantities and discounts;
- preparing the extracted data for user confirmation.

I also contributed to the design and implementation of some user interface screens, especially those related to the scanning flow and the statistics overview.

## Technologies Used

- **Swift** - main programming language.
- **SwiftUI** - user interface development.
- **Vision** - receipt detection and OCR.
- **SwiftData** - local data persistence.
- **Swift Charts** - interactive charts and statistics.
- **Xcode** - development environment.
- **iOS Simulator / iPad** - testing environment.

## Architecture

The application follows the **MVVM** architectural pattern.

The project is organized into three main layers:

- **Model**: domain entities such as receipts, products, receipt rows, stores and synonyms.
- **View**: SwiftUI screens used to interact with the application.
- **ViewModel / Logic**: managers responsible for data handling, receipt scanning and business logic.

This separation improves maintainability and keeps the scanning logic separated from the user interface.

## Core Components

### `ScansionaManager`

Handles the complete receipt recognition pipeline:

1. image selection;
2. optional automatic receipt cropping;
3. orientation normalization;
4. text recognition with Vision;
5. text grouping and preprocessing;
6. receipt parsing;
7. creation of recognized receipt and product objects.

### `DataManager`

Manages the application data and provides methods for saving, updating, deleting and querying receipts, products and related information.

### Main Screens

The main sections of the application are:

- **Scansiona** - receipt acquisition and automatic extraction;
- **Monitora** - saved receipts and products management;
- **Panoramica** - expense statistics and charts.

## Future Improvements

Possible future extensions include:

- manual adjustment of the detected receipt crop area;
- support for more supermarket receipt formats;
- family/shared expense synchronization;
- virtual shopping list with price prediction;
- sustainability scoring for receipts and products;
- gamification features to encourage sustainable purchases.

## Author

**Andrea Pisaturo**  
Computer Engineering graduate - University of Salerno
