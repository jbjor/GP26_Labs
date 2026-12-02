#include <stdio.h>

#define TILE_SIZE 16

__global__ void mysgemm(int m, int n, int k, const float *A, const float *B, float* C) {

    /********************************************************************
     *
     * Compute C = A x B
     *   where A is a (m x k) matrix
     *   where B is a (k x n) matrix
     *   where C is a (m x n) matrix
     *
     * Use shared memory for tiling
     *
     ********************************************************************/

    // INSERT KERNEL CODE HERE
    __shared__ float tileA[TILE_SIZE][TILE_SIZE];   // actual 2 D shared-memory array w/ 256 floats
    __shared__ float tileB[TILE_SIZE][TILE_SIZE];   // each element in the tile is a float that we do matrix multiplication on

    int row = blockIdx.y * TILE_SIZE + threadIdx.y; // Compute the row index of the output matrix C that this thread will compute
    int col = blockIdx.x * TILE_SIZE + threadIdx.x; // Compute the column index of the output matrix C that this thread will compute
    float sum = 0.0f;

    int numTiles = (k + TILE_SIZE - 1) / TILE_SIZE; // Compute the number of tiles needed to cover the k dimension of 
                                                    // the input matrices

    for (int tile = 0; tile < numTiles; ++tile) {   // For each output value, load an element of A and B into shared memory for multiplication
                                                    
        int aCol = tile * TILE_SIZE + threadIdx.x;  // so this is just one element of the current output value calculation
        int bRow = tile * TILE_SIZE + threadIdx.y;  // (together with this row)

        if (row < m && aCol < k) {      // Check if the thread is within the bounds of A
            tileA[threadIdx.y][threadIdx.x] = A[row * k + aCol];   // sum += A[row * k + i], where aCol = i, so this is 
                                                        // just one element of the current output value 
        } else {                                        // (together with next if statement)
            tileA[threadIdx.y][threadIdx.x] = 0.0f;
        }

        if (bRow < k && col < n) {
            tileB[threadIdx.y][threadIdx.x] = B[bRow * n + col];
        } else {
            tileB[threadIdx.y][threadIdx.x] = 0.0f;
        }

        __syncthreads();    // Synchronize threads to ensure all data is loaded into shared memory before proceeding
                            // in the middle of the thread execution, wild!

        for (int i = 0; i < TILE_SIZE; ++i) {   // Perform the multiplication for the current two elements of the ?tile?, 
            sum += tileA[threadIdx.y][i] * tileB[i][threadIdx.x];   // and accumulate the result into sum
        }

        __syncthreads();      // Synchronize threads again so that all threads have completed their multiplication before moving on
    }                         // to the next output value

    if (row < m && col < n) {   // Check if the thread is within the bounds of the output matrix
        C[row * n + col] = sum; // Store the result in the output matrix C
    }



}



void basicSgemm(char transa, char transb, int m, int n, int k, float alpha, const float *A, int lda, const float *B, int ldb, float beta, float *C, int ldc)
{
    if ((transa != 'N') && (transa != 'n')) {
	printf("unsupported value of 'transa'\n");
    	return;
    }

    if ((transb != 'N') && (transb != 'n')) {
	printf("unsupported value of 'transb'\n");
	return;
    }

    if ((alpha - 1.0f > 1e-10) || (alpha - 1.0f < -1e-10)) {
	printf("unsupported value of alpha\n");
	return;
    }

    if ((beta - 0.0f > 1e-10) || (beta - 0.0f < -1e-10)) {
	printf("unsupported value of beta\n");
	return;
    }

    // Initialize thread block and kernel grid dimensions ---------------------

    const unsigned int BLOCK_SIZE = TILE_SIZE;

    //INSERT CODE HERE
    const dim3 block(TILE_SIZE, TILE_SIZE);
    const dim3 grid((n + TILE_SIZE - 1) / TILE_SIZE,
                    (m + TILE_SIZE - 1) / TILE_SIZE);


    // Invoke CUDA kernel -----------------------------------------------------

    //INSERT CODE HERE
    mysgemm<<<grid, block>>>(m, n, k, A, B, C);



}


