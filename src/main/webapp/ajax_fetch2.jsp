<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
	<head>
		<meta charset="UTF-8">
		<title>AJAX fetch2</title>
		<style>
		    #autocomplete-list {
		        position: absolute;
		        border: 1px solid #d4d4d4;
		        border-top: none;
		        z-index: 99;
		        top: 100%;
		        left: 0;
		        right: 0;
		        max-height: 200px;
		        overflow-y: auto;
		        background-color: white;
		    }
		    #autocomplete-list div {
		        padding: 10px;
		        cursor: pointer;
		        background-color: #fff;
		        border-bottom: 1px solid #d4d4d4;
		    }
		    #autocomplete-list div:hover {
		        background-color: #e9e9e9;
		    }
		    .autocomplete-container {
		        position: relative;
		        display: inline-block;
		        width: 300px;
		    }
		</style>
	</head>
	<body>
		<div>
			<h1>AJAX fetch2</h1>
		</div>
		<div>
		    <div class="autocomplete-container">
		        <input type="text" id="artist" placeholder="아티스트명">
		        <div id="autocomplete-list"></div>
		    </div>
		    <input type="button" id="btnSearch" value="검색">
		</div>
		<div id="result"></div>
		
		<script>
		    let count = 1;
		    let debounceTimer;
		    
		    const searchMusic = async () => {
		        const artist = document.getElementById('artist').value.trim();
		        if (!artist) return;
		        
		        const params = new URLSearchParams({
		            term: artist,
		            country: 'KR',
		            media: 'music',
		            limit: 1
		        });
		        
		        try {
		            const response = await fetch(`https://itunes.apple.com/search?${params}`);
		            const data = await response.json();
		            console.log(data);
		            
		            data.results.forEach(song => {
		                const html = `
		                    <h3>${count++}. ${song.trackName}</h3>
		                    <div>
		                        <img src="${song.artworkUrl100}" style="display: inline-block">
		                        <audio controls src="${song.previewUrl}"></audio>
		                    </div>
		                    <hr>
		                `;
		                document.getElementById('result').insertAdjacentHTML('afterbegin', html);
		            });
		        } catch (error) {
		            console.error(error);
		        } finally {
		            document.getElementById('artist').value = '';
		            closeAutocomplete();
		        }
		    };
		    
		    const getAutocompleteSuggestions = async (query) => {
		        if (!query) {
		            closeAutocomplete();
		            return;
		        }
		        
		        const params = new URLSearchParams({
		            term: query,
		            country: 'KR',
		            media: 'music',
		            entity: 'musicArtist',
		            limit: 5
		        });
		        
		        try {
		            const response = await fetch(`https://itunes.apple.com/search?${params}`);
		            const data = await response.json();
		            
		            displayAutocomplete(data.results);
		        } catch (error) {
		            console.error(error);
		        }
		    };
		    
		    const displayAutocomplete = (artists) => {
		        const autocompleteList = document.getElementById('autocomplete-list');
		        autocompleteList.innerHTML = '';
		        
		        if (artists.length === 0) {
		            closeAutocomplete();
		            return;
		        }
		        
		        artists.forEach(artist => {
		            const div = document.createElement('div');
		            div.textContent = artist.artistName;
		            div.addEventListener('click', () => {
		                document.getElementById('artist').value = artist.artistName;
		                closeAutocomplete();
		            });
		            autocompleteList.appendChild(div);
		        });
		    };
		    
		    const closeAutocomplete = () => {
		        document.getElementById('autocomplete-list').innerHTML = '';
		    };
		    
		    document.getElementById('artist').addEventListener('input', (e) => {
		        clearTimeout(debounceTimer);
		        debounceTimer = setTimeout(() => {
		            getAutocompleteSuggestions(e.target.value.trim());
		        }, 300);
		    });
		    
		    document.getElementById('btnSearch').addEventListener('click', searchMusic);
		    
		    document.getElementById('artist').addEventListener('keypress', (e) => {
		        if (e.key === 'Enter') {
		            searchMusic();
		        }
		    });
		    
		    // 외부 클릭 시 자동완성 닫기
		    document.addEventListener('click', (e) => {
		        if (!e.target.closest('.autocomplete-container')) {
		            closeAutocomplete();
		        }
		    });
		</script>
	</body>
</html>