<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
	<head>
		<meta charset="UTF-8">
		<title>AJAX fetch3</title>
		<style>
		    #autocomplete-list {
		        position: absolute;
		        border: 1px solid #d4d4d4;
		        border-top: none;
		        z-index: 99;
		        top: 100%;
		        left: 0;
		        right: 0;
		        max-height: 400px;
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
		    .song-info {
		        font-size: 0.9em;
		        color: #666;
		    }
		    .status-msg {
		        color: #b00020;
		        margin: 8px 0;
		    }
		</style>
	</head>
	<body>
		<div>
			<h1>AJAX fetch3</h1>
		</div>
		<div>
		    <div class="autocomplete-container">
		        <input type="text" id="artist" placeholder="노래 제목 입력">
		        <div id="autocomplete-list"></div>
		    </div>
		</div>
		<div id="status" class="status-msg"></div>
		<div id="result"></div>
		<script>
		    let count = 1;
		    let debounceTimer;
		    let autocompleteController = null;

		    const setStatus = (msg = '') => {
		        document.getElementById('status').textContent = msg;
		    };

		    const displaySong = (song) => {
		        const artwork = song.artworkUrl100 || '';
		        const preview = song.previewUrl || '';
		        const html = `
		            <h3>${count++}. ${song.trackName ?? '(제목 없음)'}</h3>
		            <div>
		                ${artwork ? `<img src="${artwork}" style="display: inline-block" alt="album art">` : ''}
		                ${preview ? `<audio controls src="${preview}"></audio>` : '<span>미리듣기 없음</span>'}
		            </div>
		            <p>아티스트: ${song.artistName ?? '(알 수 없음)'}</p>
		            <hr>
		        `;
		        document.getElementById('result').insertAdjacentHTML('afterbegin', html);
		    };

		    const fetchItunesSongs = async (term, limit, signal) => {
		        const queryOnce = async (extraParams) => {
		            const params = new URLSearchParams({
		                term,
		                media: 'music',
		                entity: 'song',
		                ...extraParams
		            });
		            const response = await fetch(`https://itunes.apple.com/search?${params}`, { signal });
		            if (!response.ok) {
		                throw new Error(`HTTP ${response.status} ${response.statusText}`);
		            }
		            const data = await response.json();
		            return Array.isArray(data.results) ? data.results : [];
		        };

		        const pickPlayableSongs = (items) => {
		            // 곡(track)만 필터링하고 previewUrl이 있는 곡을 앞으로 정렬
		            const songs = items.filter(item => item.wrapperType === 'track' && item.kind === 'song');
		            return [
		                ...songs.filter(s => Boolean(s.previewUrl)),
		                ...songs.filter(s => !s.previewUrl)
		            ];
		        };
		        
		     	// 1차: KR에서 여유 있게 검색 후 미리듣기 있는 곡 우선 선택
		        let songs = pickPlayableSongs(await queryOnce({ country: 'KR', limit: String(Math.max(limit, 10)) }));

		     	// 2차: 미리듣기 있는 곡이 하나도 없으면 US 카탈로그 확인
		        if (!songs.some(s => Boolean(s.previewUrl))) {
		            const usSongs = pickPlayableSongs(await queryOnce({ country: 'US', limit: String(Math.max(limit, 10)) }));
		            if (usSongs.some(s => Boolean(s.previewUrl))) {
		                songs = usSongs;
		            }
		        }

		        return songs.slice(0, limit);
		    };

		    const getAutocompleteSuggestions = async (query) => {
		        if (!query) {
		            closeAutocomplete();
		            return;
		        }
		        if (autocompleteController) {
		            autocompleteController.abort();
		        }
		        autocompleteController = new AbortController();

		        try {
		            const results = await fetchItunesSongs(query, 10, autocompleteController.signal);
		            displayAutocomplete(results);
		        } catch (error) {
		            if (error.name === 'AbortError') return;
		            console.error(error);
		            closeAutocomplete();
		        }
		    };

		    const displayAutocomplete = (songs) => {
		        const autocompleteList = document.getElementById('autocomplete-list');
		        autocompleteList.innerHTML = '';
		        if (!songs.length) {
		            closeAutocomplete();
		            return;
		        }
		        songs.forEach(song => {
		            const div = document.createElement('div');
		            const title = document.createElement('strong');
		            title.textContent = song.trackName ?? '';
		            const info = document.createElement('div');
		            info.className = 'song-info';
		            info.textContent = song.artistName ?? '';

		            div.append(title, info);
		            div.addEventListener('click', () => {
		                setStatus('');
		                displaySong(song);
		                document.getElementById('artist').value = '';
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
		    document.getElementById('artist').addEventListener('keydown', (e) => {
		        if (e.key === 'Enter') {
		            searchMusic();
		        }
		    });
		    document.addEventListener('click', (e) => {
		        if (!e.target.closest('.autocomplete-container')) {
		            closeAutocomplete();
		        }
		    });
		</script>
	</body>
</html>