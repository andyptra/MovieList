# MovieList iOS App

iOS application for searching and viewing movie information using OMDb API.

## Features

- 🔍 Movie search with keywords
- 📱 Responsive and modern interface
- 💾 Image caching for optimal performance
- 🗄️ Local storage with Core Data
- 🎬 Complete movie details including rating, plot, and cast
- 🌙 Dark Mode support

## System Requirements

- **Xcode**: 14.0 or newer
- **iOS**: 15.0 or newer
- **macOS**: 12.0 or newer (for development)
- **Swift**: 5.7 or newer

## Installation

### 1. Clone Repository

```bash
git clone <repository-url>
cd MovieList
```

### 2. Open Project in Xcode

```bash
open MovieList.xcodeproj
```

Or open Xcode and select "Open a project or file", then navigate to the project folder and select `MovieList.xcodeproj`.

### 3. Configure API Key

#### Step 1: Get Your API Key
1. Visit [OMDb API](http://www.omdbapi.com/apikey.aspx) and sign up for an account
2. Get your free API key from the email confirmation

#### Step 2: Configure API Key (Choose one method)

##### Method 1: Environment Variable (Recommended for Development)
1. In Xcode, go to **Product** → **Scheme** → **Edit Scheme**
2. Select **Run** from the left sidebar
3. Go to **Arguments** tab
4. In **Environment Variables** section, add:
   - Name: `OMDB_API_KEY`
   - Value: `your_actual_api_key_here`

##### Method 2: Info.plist (Recommended for Production)
1. Right-click on your project in Xcode navigator
2. Select **Add Files to "MovieList"**
3. Create a new **Property List** file named `Info.plist`
4. Add a new row with:
   - Key: `OMDB_API_KEY`
   - Type: String
   - Value: `your_actual_api_key_here`

##### Method 3: Temporary Hardcode (Development Only)
1. Open `Services/API/APIConfig.swift`
2. Replace `YOUR_API_KEY_HERE` with your actual API key
3. **IMPORTANT**: Never commit this to version control

#### Step 3: Verify Configuration
The app will automatically detect if the API key is properly configured. If not configured, you'll see an error message in the app.

#### Security Notes
- Never commit API keys to version control
- Use environment variables for development
- Use Info.plist for distribution builds
- Consider using Keychain for highly sensitive production apps

### 4. Build and Run

1. Select target device or simulator in Xcode
2. Press `Cmd + R` or click "Run" button to build and run the application

## Struktur Project

```
MovieList/
├── Models/                 # Data models (Movie, MovieDetail)
├── Views/                  # SwiftUI Views
│   ├── Components/         # Reusable UI components
│   ├── MovieListView.swift # Main movie list screen
│   └── MovieDetailView.swift # Movie detail screen
├── ViewModels/            # MVVM ViewModels
├── Services/              # Business logic dan API services
│   ├── API/              # OMDb API integration
│   ├── CoreData/         # Core Data management
│   └── ImageCacheService.swift # Image caching
├── Extensions/           # Swift extensions
└── Assets.xcassets/     # Images dan colors
```

## How to Use

### Movie Search

1. Open the application
2. Type movie name in search bar
3. Press "Search" or Enter
4. Scroll to view search results
5. Tap on a movie to view complete details

### Movie Detail Features

- **Basic Information**: Title, year, genre, rating
- **Plot**: Movie story summary
- **Cast & Crew**: Director, writer, and main actors
- **Rating**: IMDb rating and Metascore
- **Poster**: Movie poster image (with caching)

## Technologies Used

- **SwiftUI**: Modern UI framework
- **Core Data**: Local data persistence
- **Combine**: Reactive programming
- **URLSession**: Network requests
- **NSCache**: Image caching
- **MVVM Architecture**: Clean code organization

## API Documentation

This application uses OMDb API. For complete API information, see `OMDB API Documentation.md` file.

For detailed project requirements, architecture decisions, and implementation details, see `Project Requirements.md` file.

### Main Endpoints:

- **Search**: `http://www.omdbapi.com/?s={query}&apikey={key}`
- **Detail**: `http://www.omdbapi.com/?i={imdbID}&apikey={key}`

## Troubleshooting

### Build Errors

1. **"No such module"**: Make sure all dependencies are installed
2. **API Key Error**: Make sure API key is configured correctly
3. **Simulator Issues**: Try resetting simulator or use physical device

### Runtime Issues

1. **No Search Results**: 
   - Check internet connection
   - Make sure API key is valid
   - Try different search keywords

2. **Images Not Loading**:
   - Check internet connection
   - Restart application to clear cache

## Development

### Adding New Features

1. Create new branch: `git checkout -b feature/feature-name`
2. Implement feature following MVVM architecture
3. Test on simulator and device
4. Commit and push changes

### Code Style

- Use Swift naming conventions
- Add documentation for public methods
- Follow existing code structure
- Use SwiftUI best practices

## Contributing

Contributions are welcome! Please:

1. Fork repository
2. Create feature branch
3. Commit changes
4. Push to branch
5. Create Pull Request
