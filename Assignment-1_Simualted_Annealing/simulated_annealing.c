#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>

double function(double x) {
    return (x - 3) * (x - 2);
}

int main() {
    srand(time(NULL));

    double T = 100.0;        // starting temperature
    double alpha = 0.99;     // cooling rate
    double step = 0.5;       // size of random move

    double x = 0;            // fixing the start point
    double best_x = x;
    double best_f = function(x);

    for (int iter = 0; iter < 10000; iter++) 
    {

        double x_new = x + (2.0 * rand() / RAND_MAX - 1.0) * step;
        double f_old = function(x);
        double f_new = function(x_new);
        double dE = f_new - f_old;

        // Accept move if better OR with probability exp(-dE/T)
        if (dE < 0 || exp(-dE / T) > (double)rand() / RAND_MAX) 
        {
            x = x_new;
            if (f_new < best_f) 
            {
                best_f = f_new;
                best_x = x_new;
            }
        }

        // cool down
        T *= alpha;
        if (T < 1e-6)
            break;
    }

    printf("Best x = %lf\n", best_x);
    printf("Minimum f(x) = %lf\n", best_f);
    return 0;
}

/*
optional parameters


 * sim_anneal.c
 * Simple Simulated Annealing (MINIMIZE) for f(x) = (x-3)*(x-2)
 *
 * Compile:
 *   gcc -O2 -lm -o sim_anneal sim_anneal.c
 *
 * Run:
 *   ./sim_anneal
 *
 * Optional command-line args:
 *   ./sim_anneal <max_iter> <t_start> <t_end> <x_min> <x_max> <step>
 *
 * Example:
 *   ./sim_anneal 10000 100.0 1e-4 -10.0 10.0 0.5
 
 

#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>

// target function: f(x) = (x-3)*(x-2) 
double f(double x) {
    return (x - 3.0) * (x - 2.0);
}

// uniform random double in [0,1) 
double rnd01() {
    return (double)rand() / ((double)RAND_MAX + 1.0);
}

// uniform random double in [a,b) 
double uniform(double a, double b) {
    return a + (b - a) * rnd01();
}

int main(int argc, char **argv) {
    // default parameters 
    int max_iter = 10000;
    double T_start = 100.0;
    double T_end = 1e-4;
    double x_min = -10.0;
    double x_max = 10.0;
    double step = 0.1;         // neighbor step size 

    // parse optional args 
    if (argc >= 2) max_iter = atoi(argv[1]);
    if (argc >= 3) T_start = atof(argv[2]);
    if (argc >= 4) T_end = atof(argv[3]);
    if (argc >= 5) x_min = atof(argv[4]);
    if (argc >= 6) x_max = atof(argv[5]);
    if (argc >= 7) step = atof(argv[6]);

    // seed RNG (optionally you can use a fixed seed for reproducibility) 
    srand((unsigned)time(NULL));

    // initialize 
    double current_x = uniform(x_min, x_max);
    double current_f = f(current_x);

    double best_x = current_x;
    double best_f = current_f;

    // For exponential cooling we use: T = T_start * (T_end/T_start)^(k/max_iter) 
    for (int k = 0; k < max_iter; ++k) {
        double progress = (double)k / (double)max_iter;
        double T = T_start *( pow((T_end / T_start), progress));

        // propose neighbor: current_x + uniform(-step, step) 
        double cand_x = current_x + uniform(-step, step);

        // clamp into domain 
        if (cand_x < x_min) cand_x = x_min;
        if (cand_x > x_max) cand_x = x_max;

        double cand_f = f(cand_x);

        // We are MINIMIZING 
        double delta = cand_f - current_f; // if delta < 0 => improvement 

        if (delta < 0.0) {
            // accept improvement 
            current_x = cand_x;
            current_f = cand_f;
            if (current_f < best_f) {
                best_f = current_f;
                best_x = current_x;
            }
        } else {
            // accept worse solution with probability exp(-delta / T) 
            double p = exp(-delta / T);
            if (rnd01() < p) {
                current_x = cand_x;
                current_f = cand_f;
            }
        }

        // optional: print progress every so often 
        if ((k & 1023) == 0)
         { // print every 1024 iterations 
            printf("iter %6d  T = %.6g  current_x = %.6g  current_f = %.6g  best_x = %.6g  best_f = %.6g\n",
                   k, T, current_x, current_f, best_x, best_f);
        }
    }

    printf("\n=== RESULT ===\n");
    printf("Best x found : %.8g\n", best_x);
    printf("Minimum f(x) : %.12g\n", best_f);
    printf("Theoretical  : x=2.5 f=0.25\n");

    return 0;
}
*/

