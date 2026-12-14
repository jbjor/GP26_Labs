#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>

#define GAME_STATE_SAVE_COUNT 10

static char *savedStates[GAME_STATE_SAVE_COUNT];
static uint64_t savedHashes[GAME_STATE_SAVE_COUNT];
static size_t nextSaveIndex;
static size_t savedCount;

bool gameLoops = false;

static uint64_t hashText(const char *text, size_t length)
{
    uint64_t hash = UINT64_C(14695981039346656037);

    for (size_t i = 0; i < length; ++i) {
        hash ^= (unsigned char)text[i];
        hash *= UINT64_C(1099511628211);
    }

    return hash;
}

int saveGameState(const int *state, size_t length)
{
    if ((length > 0 && state == NULL) || length == (size_t)-1) {
        return -1;
    }

    char *text = malloc(length + 1);
    if (text == NULL) {
        return -1;
    }

    for (size_t i = 0; i < length; ++i) {
        if (state[i] != 0 && state[i] != 1) {
            free(text);
            return -1;
        }
        text[i] = (char)('0' + state[i]);
    }
    text[length] = '\0';

    uint64_t newestHash = hashText(text, length);
    bool hashMatch = false;

    for (size_t i = 0; i < savedCount; ++i) {
        if (savedHashes[i] == newestHash) {
            hashMatch = true;
            break;
        }
    }

    free(savedStates[nextSaveIndex]);
    savedStates[nextSaveIndex] = text;
    savedHashes[nextSaveIndex] = newestHash;

    nextSaveIndex = (nextSaveIndex + 1) % GAME_STATE_SAVE_COUNT;
    if (savedCount < GAME_STATE_SAVE_COUNT) {
        ++savedCount;
    }

    gameLoops = hashMatch;
    return 0;
}

void clearGameStateSaves(void)
{
    for (size_t i = 0; i < GAME_STATE_SAVE_COUNT; ++i) {
        free(savedStates[i]);
        savedStates[i] = NULL;
        savedHashes[i] = 0;
    }

    nextSaveIndex = 0;
    savedCount = 0;
    gameLoops = false;
}